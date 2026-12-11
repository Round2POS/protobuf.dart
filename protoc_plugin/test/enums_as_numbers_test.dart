// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:fixnum/fixnum.dart';
import 'package:protobuf/protobuf.dart';
import 'package:test/test.dart';

import '../out/protos/google/protobuf/any.pb.dart';
import '../out/protos/google/protobuf/struct.pb.dart';
import '../out/protos/google/protobuf/timestamp.pb.dart';
import '../out/protos/google/protobuf/unittest.pb.dart';
import '../out/protos/proto3_enum.pb.dart';

EnumHolder allEnumsSet() => EnumHolder()
  ..color = Color.RED
  ..packedColors.addAll([Color.GREEN, Color.RED])
  ..unpackedColors.add(Color.GREEN)
  ..colorMap['a'] = Color.GREEN
  ..inner = (Inner()..color = Color.GREEN)
  ..inners.add(Inner()..color = Color.RED)
  ..time = (Timestamp()..seconds = Int64(1))
  ..value = (Value()..nullValue = NullValue.NULL_VALUE)
  ..count = 3;

void main() {
  test('names are the default', () {
    expect(allEnumsSet().toProto3Json(), {
      'color': 'RED',
      'packedColors': ['GREEN', 'RED'],
      'unpackedColors': ['GREEN'],
      'colorMap': {'a': 'GREEN'},
      'inner': {'color': 'GREEN'},
      'inners': [
        {'color': 'RED'}
      ],
      'time': '1970-01-01T00:00:01Z',
      'value': null,
      'count': 3,
    });
  });

  test('every enum field writes its number', () {
    expect(allEnumsSet().toProto3Json(enumsAsNumbers: true), {
      'color': 1,
      'packedColors': [2, 1],
      'unpackedColors': [2],
      'colorMap': {'a': 2},
      'inner': {'color': 2},
      'inners': [
        {'color': 1}
      ],
      'time': '1970-01-01T00:00:01Z',
      'value': null,
      'count': 3,
    });
  });

  test('numbers read back into an equal message', () {
    // Timestamp and a null Value do not round-trip to an equal message even
    // with names, so leave them out.
    final message = allEnumsSet()
      ..clearTime()
      ..clearValue();
    final json = message.toProto3Json(enumsAsNumbers: true);
    expect(EnumHolder()..mergeFromProto3Json(json), message);
  });

  test('proto2 enum fields write numbers too', () {
    final message = TestAllTypes()
      ..optionalNestedEnum = TestAllTypes_NestedEnum.BAZ
      ..repeatedForeignEnum.add(ForeignEnum.FOREIGN_BAR);
    final json = message.toProto3Json(enumsAsNumbers: true);
    expect(json, {
      'optionalNestedEnum': 3,
      'repeatedForeignEnum': [5],
    });
    expect(TestAllTypes()..mergeFromProto3Json(json), message);
  });

  test('a message inside Any writes numbers', () {
    final registry = TypeRegistry([EnumHolder()]);
    final any = Any.pack(EnumHolder()..color = Color.GREEN);
    expect(any.toProto3Json(typeRegistry: registry, enumsAsNumbers: true), {
      '@type': 'type.googleapis.com/proto3_enum.EnumHolder',
      'color': 2,
    });
    expect(any.toProto3Json(typeRegistry: registry), {
      '@type': 'type.googleapis.com/proto3_enum.EnumHolder',
      'color': 'GREEN',
    });
  });

  test('Struct keeps writing null for NullValue', () {
    final struct = Struct()
      ..fields['n'] = (Value()..nullValue = NullValue.NULL_VALUE)
      ..fields['l'] = (Value()
        ..listValue = (ListValue()
          ..values.add(Value()..nullValue = NullValue.NULL_VALUE)));
    expect(struct.toProto3Json(enumsAsNumbers: true), {
      'n': null,
      'l': [null],
    });
  });
}
