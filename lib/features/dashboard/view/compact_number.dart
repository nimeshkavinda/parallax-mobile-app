/// Shortens [value] for a stat card, as the Dashboard design draws it.
///
/// Below 1,000 the value is rounded to a whole number ("999"). From 1,000
/// it is shown in thousands with one decimal ("3.1k", "234.1k"), and from
/// a million in millions ("1.2M").
String compactNumber(num value) {
  final sign = value < 0 ? '-' : '';
  final size = value.abs();
  if (size.round() < 1000) return '$sign${size.round()}';
  final thousands = (size / 1000).toStringAsFixed(1);
  // 999,950 rounds to "1000.0" thousands, which reads better as "1.0M".
  if (double.parse(thousands) < 1000) return '$sign${thousands}k';
  return '$sign${(size / 1000000).toStringAsFixed(1)}M';
}
