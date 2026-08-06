import 'package:flutter_test/flutter_test.dart';

import 'package:rosheta_app/core/format.dart';
import 'package:rosheta_app/data/card_gateway.dart';

void main() {
  test('fmtPrice formats prices correctly', () {
    expect(fmtPrice(100), '100');
    expect(fmtPrice(100.0), '100');
    expect(fmtPrice(12.5), '12.5');
  });

  test('Luhn validation rejects invalid card numbers', () {
    expect(CardGateway.validate(const CardDetails(
      holder: 'Ahmed Ali',
      number: '4242424242424242',
      expiry: '12/30',
      cvv: '123',
    )), isNull);
    expect(CardGateway.validate(const CardDetails(
      holder: 'Ahmed Ali',
      number: '4242424242424241',
      expiry: '12/30',
      cvv: '123',
    )), isNotNull);
  });
}
