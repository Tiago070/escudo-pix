import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/core/formatar_data.dart';

void main() {
  test('formata a data ISO 8601 com hora local', () {
    expect(
      formatarData('2026-02-03T04:05:06'),
      '03/02/2026 às 04:05',
    );
  });
}
