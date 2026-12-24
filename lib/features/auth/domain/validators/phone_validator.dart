final _egyptianMobile = RegExp(r'^(?:\+20|0)?(1[0125]\d{8})$');

String? normalizePhone(String input) {
  final match = _egyptianMobile.firstMatch(input);
  return match == null ? null : '+20${match.group(1)}';
}
