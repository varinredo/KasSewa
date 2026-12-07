/// Proporsi progres yang dipakai bersama oleh [ProgressBar] dan
/// [ProgressRing] (DESIGN.md §4.1, SCR-07, A11Y-14).
({double value, int persen}) hitungProgres({
  required int terbayar,
  required int total,
}) {
  if (total <= 0) return (value: 1, persen: 100);
  final value = (terbayar / total).clamp(0.0, 1.0);
  return (value: value, persen: (value * 100).round());
}
