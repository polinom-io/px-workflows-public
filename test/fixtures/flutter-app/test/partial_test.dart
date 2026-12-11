import 'package:fixture_app/price.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds tax', () => expect(withTax(200, 10), 220));
}
