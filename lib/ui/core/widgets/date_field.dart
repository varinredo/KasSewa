import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import 'inline_error.dart';

/// Field tanggal berupa [ListTile] dengan tanggal terformat dan ikon
/// kalender (DESIGN.md §4.1).
///
/// [onChanged] null membuat field nonaktif. Picker memakai komponen Material
/// dengan teks bantuan berbahasa Indonesia (SCR-53).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;
    final tanggal = value == null ? null : tanggalSaja(value!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          enabled: enabled,
          leading: const ExcludeSemantics(
            child: Icon(Icons.calendar_today_outlined),
          ),
          title: Text(label),
          subtitle: Text(
            tanggal == null ? 'Pilih tanggal' : formatTanggal(tanggal),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: enabled
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
          onTap: enabled ? () => _pilihTanggal(context, tanggal) : null,
        ),
        if (errorText != null) InlineError(errorText!),
      ],
    );
  }

  Future<void> _pilihTanggal(BuildContext context, DateTime? awal) async {
    final pertama = firstDate ?? DateTime(2000);
    final terakhir = lastDate ?? DateTime(2100);
    final sekarang = tanggalSaja(DateTime.now());
    final inisial = _clamp(awal ?? sekarang, pertama, terakhir);
    final hasil = await showDatePicker(
      context: context,
      initialDate: inisial,
      firstDate: pertama,
      lastDate: terakhir,
      helpText: 'Pilih tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (hasil != null) onChanged!(hasil);
  }

  static DateTime _clamp(DateTime value, DateTime min, DateTime max) {
    if (value.isBefore(min)) return min;
    if (value.isAfter(max)) return max;
    return value;
  }
}
