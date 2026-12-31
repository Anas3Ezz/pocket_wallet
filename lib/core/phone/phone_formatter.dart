String formatPhone(String phone) {
  final digits = phone.substring(3);
  return '\u2066+20 ${digits.substring(0, 2)} ${digits.substring(2, 6)} '
      '${digits.substring(6)}\u2069';
}
