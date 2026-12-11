// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for open enum fields: numbers the enum class does not define survive
// decoding, copying and encoding. The classes below have the shape protoc_plugin
// generates for a proto3 enum.

import 'package:protobuf/protobuf.dart';
import 'package:test/test.dart';

class Color extends ProtobufEnum {
  static const Color unspecified = Color._(0, 'UNSPECIFIED');
  static const Color red = Color._(1, 'RED');

  static const List<Color> values = <Color>[unspecified, red];

  static final Map<int, Color> _byValue = ProtobufEnum.initByValue(values);
  static Color? valueOf(int value) => _byValue[value];
  static Color $unknown(int value) => _UnknownColor(value);

  const Color._(super.v, super.n);
}

class _UnknownColor extends Color with UnknownEnumValue {
  _UnknownColor(int value) : super._(value, '');
}

class Shade extends ProtobufEnum {
  static Shade $unknown(int value) => _UnknownShade(value);

  const Shade._(super.v, super.n);
}

class _UnknownShade extends Shade with UnknownEnumValue {
  _UnknownShade(int value) : super._(value, '');
}

/// Holds open enum fields at tags 1 to 5 and a closed one at tag 6.
class Holder extends GeneratedMessage {
  static final _i = BuilderInfo('Holder', createEmptyInstance: Holder.new)
    ..e<Color>(1, 'color', PbFieldType.OE,
        defaultOrMaker: Color.unspecified,
        valueOf: Color.valueOf,
        enumValues: Color.values,
        unknownEnum: Color.$unknown)
    ..pc<Color>(2, 'packed', PbFieldType.KE,
        valueOf: Color.valueOf,
        enumValues: Color.values,
        defaultEnumValue: Color.unspecified,
        unknownEnum: Color.$unknown)
    ..pc<Color>(3, 'unpacked', PbFieldType.PE,
        valueOf: Color.valueOf,
        enumValues: Color.values,
        defaultEnumValue: Color.unspecified,
        unknownEnum: Color.$unknown)
    ..m<String, Color>(4, 'colorMap',
        entryClassName: 'Holder.ColorMapEntry',
        keyFieldType: PbFieldType.OS,
        valueFieldType: PbFieldType.OE,
        valueOf: Color.valueOf,
        enumValues: Color.values,
        valueDefaultOrMaker: Color.unspecified,
        defaultEnumValue: Color.unspecified,
        unknownEnum: Color.$unknown)
    ..aOM<Holder>(5, 'child', subBuilder: Holder.new)
    ..e<Color>(6, 'closed', PbFieldType.OE,
        defaultOrMaker: Color.unspecified,
        valueOf: Color.valueOf,
        enumValues: Color.values)
    ..hasRequiredFields = false;

  Holder();

  factory Holder.fromBuffer(List<int> bytes) =>
      Holder()..mergeFromBuffer(bytes);

  @override
  BuilderInfo get info_ => _i;

  @override
  Holder createEmptyInstance() => Holder();

  @override
  Holder clone() => Holder()..mergeFromMessage(this);

  Color get color => $_getN(0);
  set color(Color v) => setField(1, v);
  List<Color> get packed => $_getList(1);
  List<Color> get unpacked => $_getList(2);
  Map<String, Color> get colorMap => $_getMap(3);
  Holder get child => $_getN(4);
  Color get closed => $_getN(5);
}

/// Has the wire shape of [Holder], with int32 fields in place of the enums.
class RawHolder extends GeneratedMessage {
  static final _i = BuilderInfo('Holder', createEmptyInstance: RawHolder.new)
    ..a<int>(1, 'color', PbFieldType.O3)
    ..p<int>(2, 'packed', PbFieldType.K3)
    ..p<int>(3, 'unpacked', PbFieldType.P3)
    ..m<String, int>(4, 'colorMap',
        entryClassName: 'Holder.ColorMapEntry',
        keyFieldType: PbFieldType.OS,
        valueFieldType: PbFieldType.O3)
    ..aOM<RawHolder>(5, 'child', subBuilder: RawHolder.new)
    ..a<int>(6, 'closed', PbFieldType.O3)
    ..hasRequiredFields = false;

  RawHolder();

  factory RawHolder.fromBuffer(List<int> bytes) =>
      RawHolder()..mergeFromBuffer(bytes);

  @override
  BuilderInfo get info_ => _i;

  @override
  RawHolder createEmptyInstance() => RawHolder();

  @override
  RawHolder clone() => RawHolder()..mergeFromMessage(this);

  set color(int v) => setField(1, v);
  List<int> get packed => $_getList(1);
  List<int> get unpacked => $_getList(2);
  Map<String, int> get colorMap => $_getMap(3);
  set child(RawHolder v) => setField(5, v);
  set closed(int v) => setField(6, v);
}

RawHolder rawWithUnknowns() => RawHolder()
  ..color = 99
  ..packed.addAll([1, 98])
  ..unpacked.addAll([97, 0])
  ..colorMap['x'] = 96
  ..child = (RawHolder()..color = 95);

void main() {
  group('unknown enum value', () {
    test('equals another with the same number and class', () {
      expect(Color.$unknown(99), Color.$unknown(99));
      expect(Color.$unknown(99).hashCode, Color.$unknown(99).hashCode);
      expect(Color.$unknown(99), isNot(Color.$unknown(98)));
      expect(Color.$unknown(0), isNot(Shade.$unknown(0)));
    });

    test('differs from the known values', () {
      expect(Color.$unknown(99), isNot(Color.red));
      expect(Color.red, isNot(Color.$unknown(99)));
    });

    test('keeps its number and has no name', () {
      final value = Color.$unknown(99);
      expect(value.value, 99);
      expect(value.name, '');
      expect(value.toString(), '99');
      expect(value, isA<UnknownEnumValue>());
      expect(Color.red, isNot(isA<UnknownEnumValue>()));
    });
  });

  group('binary', () {
    test('decoding keeps unknown numbers in every open enum field', () {
      final holder = Holder.fromBuffer(rawWithUnknowns().writeToBuffer());
      expect(holder.color.value, 99);
      expect(holder.packed.map((e) => e.value), [1, 98]);
      expect(holder.unpacked.map((e) => e.value), [97, 0]);
      expect(holder.colorMap['x']!.value, 96);
      expect(holder.child.color.value, 95);
      expect(holder.unknownFields.isEmpty, isTrue);
    });

    test('decoding keeps known values as the const singletons', () {
      final holder = Holder.fromBuffer(rawWithUnknowns().writeToBuffer());
      expect(identical(holder.packed[0], Color.red), isTrue);
      expect(identical(holder.unpacked[1], Color.unspecified), isTrue);
    });

    test('re-encoding writes the unknown numbers back', () {
      final raw = rawWithUnknowns();
      final holder = Holder.fromBuffer(raw.writeToBuffer());
      expect(RawHolder.fromBuffer(holder.writeToBuffer()), raw);
    });

    test('a closed enum field still moves the number to unknown fields', () {
      final holder =
          Holder.fromBuffer((RawHolder()..closed = 99).writeToBuffer());
      expect(holder.closed, Color.unspecified);
      expect(holder.unknownFields.getField(6)!.varints.single.toInt(), 99);
    });
  });

  group('message with an unknown enum value', () {
    late Holder holder;
    setUp(() {
      holder = Holder.fromBuffer(rawWithUnknowns().writeToBuffer());
    });

    test('equals and hashes like another decoded from the same bytes', () {
      final other = Holder.fromBuffer(rawWithUnknowns().writeToBuffer());
      expect(other, holder);
      expect(other.hashCode, holder.hashCode);
      expect(Holder()..color = Color.$unknown(98), isNot(holder));
    });

    test('keeps the value when another field changes', () {
      holder.packed.add(Color.red);
      holder.colorMap['y'] = Color.red;
      expect(holder.color.value, 99);
      expect(holder.colorMap['x']!.value, 96);
    });

    test('keeps the value through deepCopy and clone', () {
      expect(holder.deepCopy(), holder);
      expect(holder.deepCopy().color.value, 99);
      expect(holder.clone(), holder);
      expect(holder.clone().child.color.value, 95);
    });

    test('keeps the value through freeze and rebuild', () {
      holder.freeze();
      final rebuilt = holder.rebuild((h) => h.packed.add(Color.red));
      expect(rebuilt.color.value, 99);
      expect(rebuilt.packed.map((e) => e.value), [1, 98, 1]);
      expect(rebuilt.colorMap['x']!.value, 96);
    });
  });

  group('proto3 JSON', () {
    final json = {
      'color': 99,
      'packed': [1, 98],
      'unpacked': [97, 0],
      'colorMap': {'x': 96},
      'child': {'color': 95},
    };

    test('decoding keeps unknown numbers', () {
      final holder = Holder()..mergeFromProto3Json(json);
      expect(holder, Holder.fromBuffer(rawWithUnknowns().writeToBuffer()));
    });

    test('writing numbers gives the numbers back', () {
      final holder = Holder()..mergeFromProto3Json(json);
      expect(holder.toProto3Json(enumsAsNumbers: true), json);
    });

    test('writing names uses the number where there is no name', () {
      final holder = Holder()..mergeFromProto3Json(json);
      expect(holder.toProto3Json(), {
        'color': 99,
        'packed': ['RED', 98],
        'unpacked': [97, 'UNSPECIFIED'],
        'colorMap': {'x': 96},
        'child': {'color': 95},
      });
    });

    test('an unknown name still throws', () {
      expect(() => Holder()..mergeFromProto3Json({'color': 'BLUE'}),
          throwsFormatException);
    });

    test('an unknown number in a closed field still throws', () {
      expect(() => Holder()..mergeFromProto3Json({'closed': 99}),
          throwsFormatException);
    });
  });
}
