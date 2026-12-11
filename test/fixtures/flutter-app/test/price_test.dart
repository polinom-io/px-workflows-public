import 'package:fixture_app/price.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds tax', () => expect(withTax(1000, 19), 1190));
  test('labels free', () => expect(label(0), 'free'));
  test('labels amount', () => expect(label(5), '\$5'));
}
