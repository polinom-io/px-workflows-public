/// Adds a percentage tax to a net amount in whole currency units.
int withTax(int net, int percent) => net + (net * percent) ~/ 100;

/// Returns a label for an amount.
String label(int amount) => amount == 0 ? 'free' : '\$$amount';

/// Fails analysis: assigns a String to an int.
int broken() {
  int value = 'not a number';
  return value;
}
