// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test/test.dart';

import '../out/protos/enum_label.pb.dart';

void main() {
  test('label is the value\'s label option', () {
    expect(Provider.PROVIDER_PAX.label, 'Pax');
    expect(Provider.PROVIDER_UNKNOWN.label, 'Unknown');
  });

  test('label keeps quotes and dollar signs', () {
    expect(Provider.PROVIDER_VALOR.label, r"Valor's $ay");
  });

  test('a value with no label option reads as its number', () {
    expect(Provider.PROVIDER_NO_LABEL.label, '3');
  });

  test('a number the enum does not define reads as that number', () {
    final holder = ProviderHolder.fromJson({'provider': 9});

    expect(holder.provider.label, '9');
  });

  test('an enum with no label options keeps a value named label', () {
    expect(Unlabeled.label.value, 1);
  });
}
