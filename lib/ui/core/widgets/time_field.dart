import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import 'inline_error.dart';

/// Field jam berupa [ListTile] dengan jam `HH:mm` dan ikon jam
/// (DESIGN.md §4.1, CPY-09).
///
/// [onChanged] null membuat field nonaktif. Picker memakai komponen Material
/// dengan teks bantuan berbahasa Indonesia (SCR-53).
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.errorText,
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;
    final jam = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          enabled: enabled,
          leading: const ExcludeSemantics(child: Icon(Icons.access_time)),
          title: Text(label),
          subtitle: Text(
            jam == null ? 'Pilih jam' : formatJam(jam.hour, jam.minute),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: enabled
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
          onTap: enabled ? () => _pilihJam(context, jam) : null,
        ),
        if (errorText != null) InlineError(errorText!),
      ],
    );
  }

  Future<void> _pilihJam(BuildContext context, TimeOfDay? awal) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: awal ?? TimeOfDay.now(),
      helpText: 'Pilih jam',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (hasil != null) onChanged!(hasil);
  }
}
