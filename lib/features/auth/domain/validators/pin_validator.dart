final _sixDigits = RegExp(r'^\d{6}$');

bool isStrongPin(String pin) {
  if (!_sixDigits.hasMatch(pin)) return false;
  const ascending = '0123456789';
  const descending = '9876543210';
  final allSame = pin.split('').toSet().length == 1;
  return !allSame && !ascending.contains(pin) && !descending.contains(pin);
}
