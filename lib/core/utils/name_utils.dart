({String first, String last}) splitDisplayName(String? displayName) {
  final text = (displayName ?? '').trim();
  if (text.isEmpty) return (first: '', last: '');
  final parts = text.split(RegExp(r'\s+'));
  return (first: parts.first, last: parts.skip(1).join(' '));
}
