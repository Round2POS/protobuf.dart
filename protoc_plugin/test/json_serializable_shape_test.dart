// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:test/test.dart';

import '../out/protos/google/protobuf/timestamp.pb.dart';
import '../out/protos/proto3_enum.pb.dart';

void main() {
  test('toJson writes proto3 JSON with enums as numbers', () {
    final holder = EnumHolder()
      ..color = Color.RED
      ..inner = (Inner()..color = Color.GREEN)
      ..time = (Timestamp()..seconds = Int64(1));

    expect(holder.toJson(), {
      'color': 1,
      'inner': {'color': 2},
      'time': '1970-01-01T00:00:01Z',
    });
  });

  test('fromJson reads enum numbers and names', () {
    final holder = EnumHolder.fromJson({
      'color': 2,
      'inner': {'color': 'GREEN'},
    });

    expect(holder.color, Color.GREEN);
    expect(holder.inner.color, Color.GREEN);
  });

  test('fromJson skips unknown keys', () {
    final holder = EnumHolder.fromJson({'count': 3, 'refTxnID': 'legacy'});

    expect(holder.count, 3);
  });

  test('jsonEncode writes a message through toJson', () {
    final encoded = jsonEncode({'holder': EnumHolder()..count = 3});

    expect(encoded, '{"holder":{"count":3}}');
  });

  test('google.protobuf messages keep fromJson(String)', () {
    final timestamp = Timestamp.fromJson('{"1": "5"}');

    expect(timestamp.seconds, Int64(5));
  });
}
