String _two(int n) => n.toString().padLeft(2, '0');

/// HH:mm of an ISO time, or empty.
String clockTime(String? iso) {
  final t = DateTime.tryParse('$iso')?.toLocal();
  return t == null ? '' : '${_two(t.hour)}:${_two(t.minute)}';
}

/// yyyy-MM-dd  HH:mm of an ISO time, or a dash.
String dateTimeLabel(String? iso) {
  final t = DateTime.tryParse('$iso')?.toLocal();
  return t == null ? '-' : '${t.year}-${_two(t.month)}-${_two(t.day)}  ${clockTime(iso)}';
}
