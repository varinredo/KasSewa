import 'package:material_ui/material_ui.dart';

import '../../../domain/models/backup_data.dart';
import '../../core/tokens.dart';
import '../../core/widgets/inline_error.dart';

/// Ringkasan isi backup + konfirmasi replace-all (SCR-52).
class ImportBackupDialog extends StatelessWidget {
  const ImportBackupDialog({super.key, required this.backup});

  final BackupData backup;

  static Future<bool> show(
    BuildContext context, {
    required BackupData backup,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ImportBackupDialog(backup: backup),
    );
    return result ?? false;
  }

  bool get _versiDidukung => !backup.versiLebihBaru;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Impor Backup'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Versi ${backup.versi}'),
          Text(
            'Tagihan ${backup.kewajiban.length} · Pembayaran ${backup.pembayaran.length}',
          ),
          Text(
            'Penyesuaian ${backup.penyesuaian.length} · Foto bukti ${backup.buktiFoto.length}',
          ),
          if (!_versiDidukung) ...[
            const SizedBox(height: AppSpacing.sm),
            InlineError(
              'Backup versi ${backup.versi} lebih baru dari aplikasi.',
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const Text('Seluruh data saat ini akan diganti.'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: _versiDidukung
              ? () => Navigator.of(context).pop(true)
              : null,
          child: const Text('Impor'),
        ),
      ],
    );
  }
}
