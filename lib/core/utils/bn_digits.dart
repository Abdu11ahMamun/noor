const _bnDigits = ['০','১','২','৩','৪','৫','৬','৭','৮','৯'];

String toBn(num n, {int decimals = 0}) {
  return n.toStringAsFixed(decimals)
    .replaceAllMapped(RegExp(r'\d'), (m) => _bnDigits[int.parse(m[0]!)]);
}

String toBnFormatted(int n) {
  // Adds comma separator: 2600 → ২,৬০০
  final formatted = n.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  return formatted.replaceAllMapped(
    RegExp(r'\d'),
    (m) => _bnDigits[int.parse(m[0]!)],
  );
}
