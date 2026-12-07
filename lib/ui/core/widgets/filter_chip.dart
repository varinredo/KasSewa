import 'package:material_ui/material_ui.dart' hide FilterChip;

/// Satu pilihan filter (DESIGN.md §4.1).
///
/// Memakai [ChoiceChip] Material sehingga semantics terpilih/nonaktif bawaan
/// tetap tersedia. Warna terpilih berasal dari `ChipThemeData` di
/// `app_theme.dart` (`primaryContainer`), bukan style ad hoc (CMP-16).
class FilterChip extends StatelessWidget {
  const FilterChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
  });

  final String label;
  final bool selected;

  /// Null membuat chip nonaktif (disabled).
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
