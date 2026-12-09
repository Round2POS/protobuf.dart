// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:protobuf/protobuf.dart';
import 'package:test/test.dart';

import '../out/protos/google/protobuf/unittest.pb.dart';
import '../out/protos/proto3_enum.pb.dart';

/// [EnumHolder] with numbers [Color] does not define in every enum field.
EnumHolder holderWithUnknowns() => EnumHolder()
  ..color = Color.$unknown(99)
  ..packedColors.addAll([Color.RED, Color.$unknown(98)])
  ..unpackedColors.addAll([Color.$unknown(97), Color.GREEN])
  ..colorMap['x'] = Color.$unknown(96)
  ..inner = (Inner()..color = Color.$unknown(95))
  ..count = 7;

void main() {
  test('known values stay const singletons', () {
    expect(identical(Color.RED, Color.valueOf(1)), isTrue);
    expect(Color.valueOf(99), isNull);
    final decoded = EnumHolder.fromBuffer(
        (EnumHolder()..color = Color.GREEN).writeToBuffer());
    expect(identical(decoded.color, Color.GREEN), isTrue);
  });

  test('an unknown value equals another with the same number', () {
    expect(Color.$unknown(99), Color.$unknown(99));
    expect(Color.$unknown(99).hashCode, Color.$unknown(99).hashCode);
    expect(Color.$unknown(99), isNot(Color.$unknown(98)));
    expect(Color.$unknown(99), isA<UnknownEnumValue>());
    expect(Color.$unknown(99).value, 99);
  });

  group('binary', () {
    test('round trip keeps every unknown number', () {
      final bytes = holderWithUnknowns().writeToBuffer();
      final decoded = EnumHolder.fromBuffer(bytes);
      expect(decoded.color.value, 99);
      expect(decoded.packedColors.map((c) => c.value), [1, 98]);
      expect(decoded.unpackedColors.map((c) => c.value), [97, 2]);
      expect(decoded.colorMap['x']!.value, 96);
      expect(decoded.inner.color.value, 95);
      expect(decoded.unknownFields.isEmpty, isTrue);
      expect(decoded, holderWithUnknowns());
      expect(decoded.hashCode, holderWithUnknowns().hashCode);
      expect(decoded.writeToBuffer(), bytes);
    });

    test('a proto2 enum field still moves the number to unknown fields', () {
      // Tag 21 (optional_nested_enum) as a varint, then the value 99.
      final message = TestAllTypes.fromBuffer([0xA8, 0x01, 99]);
      expect(message.hasOptionalNestedEnum(), isFalse);
      expect(message.unknownFields.getField(21)!.varints.single.toInt(), 99);
    });
  });

  group('message with an unknown value', () {
    test('keeps it while other fields change', () {
      final holder = EnumHolder.fromBuffer(holderWithUnknowns().writeToBuffer())
        ..count = 8
        ..packedColors.add(Color.GREEN)
        ..colorMap['y'] = Color.RED;
      expect(holder.color.value, 99);
      expect(holder.colorMap['x']!.value, 96);
      expect(holder.inner.color.value, 95);
    });

    test('keeps it through deepCopy and clone', () {
      final holder = holderWithUnknowns();
      expect(holder.deepCopy(), holder);
      expect(holder.deepCopy().inner.color.value, 95);
      // ignore: deprecated_member_use_from_same_package
      expect(holder.clone(), holder);
    });

    test('keeps it through freeze and rebuild', () {
      final holder = holderWithUnknowns()..freeze();
      final rebuilt = holder.rebuild((h) => h.count = 9);
      expect(rebuilt.color.value, 99);
      expect(rebuilt.unpackedColors.first.value, 97);
      expect(rebuilt.colorMap['x']!.value, 96);
      expect(rebuilt.inner.color.value, 95);
      expect(rebuilt, isNot(holder));
      expect(rebuilt.rebuild((h) => h.count = 7), holder);
    });
  });

  group('proto3 JSON', () {
    final numbers = {
      'color': 99,
      'packedColors': [1, 98],
      'unpackedColors': [97, 2],
      'colorMap': {'x': 96},
      'inner': {'color': 95},
      'count': 7,
    };

    test('decoding numbers keeps unknown ones', () {
      expect(EnumHolder()..mergeFromProto3Json(numbers), holderWithUnknowns());
    });

    test('writing numbers writes the unknown numbers', () {
      expect(holderWithUnknowns().toProto3Json(enumsAsNumbers: true), numbers);
    });

    test('writing names writes numbers where there is no name', () {
      expect(holderWithUnknowns().toProto3Json(), {
        'color': 99,
        'packedColors': ['RED', 98],
        'unpackedColors': [97, 'GREEN'],
        'colorMap': {'x': 96},
        'inner': {'color': 95},
        'count': 7,
      });
    });

    test('unknown names keep the upstream behavior', () {
      expect(() => EnumHolder()..mergeFromProto3Json({'color': 'BLUE'}),
          throwsFormatException);
      final holder = EnumHolder()
        ..mergeFromProto3Json({'color': 'BLUE'}, ignoreUnknownFields: true);
      expect(holder.hasColor(), isFalse);
    });

    test('a proto2 enum field still rejects an unknown number', () {
      expect(
          () => TestAllTypes()..mergeFromProto3Json({'optionalNestedEnum': 99}),
          throwsFormatException);
    });
  });
}
