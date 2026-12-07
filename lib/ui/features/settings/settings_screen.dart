import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/backup_data.dart';
import '../../../domain/models/perjanjian_sewa.dart';
import '../../../domain/services/backup_file_gateway.dart';
import '../../../domain/services/izin_notifikasi.dart';
import '../../../domain/services/kassewa_service.dart';

import '../../core/app_info.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/success_snack_bar.dart';
import '../../core/widgets/time_field.dart';
import 'edit_sewa_dialog.dart';
import 'settings_view_model.dart';
import 'ubah_tarif_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.service,
    this.gateway,
    this.izinNotifikasi,
  });

  final KasSewaService service;
  final BackupFileGateway? gateway;
  final IzinNotifikasiGateway? izinNotifikasi;

  BackupFileGateway get _gateway => gateway ?? const _NoopBackupFileGateway();

  IzinNotifikasiGateway get _izin =>
      izinNotifikasi ?? const IzinNotifikasiDiizinkan();

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = SettingsViewModel(service: widget.service);
    _vm.addListener(_onChange);
    _vm.muat();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _nonaktifkan() async {
    final perjanjian = _vm.perjanjian;
    if (perjanjian == null || !perjanjian.aktif) return;
    final mulai = tanggalSaja(perjanjian.tanggalMulai);
    final today = tanggalSaja(_vm.hariIni);
    if (today.isBefore(mulai)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sewa belum dimulai.')));
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: mulai,
      lastDate: today,
      helpText: 'Tanggal berakhir',
    );
    if (picked == null || !mounted) return;

    final ok = await ConfirmDialog.show(
      context,
      title: 'Nonaktifkan Sewa?',
      message:
          'Sewa akan berakhir pada ${formatTanggal(picked)}. Setelah itu '
          'data hanya bisa dilihat dan Tagihan yang tersisa tetap bisa dibayar.',
      confirmLabel: 'Nonaktifkan',
      destructive: true,
    );
    if (!ok || !mounted) return;

    final error = await _vm.nonaktifkanPerjanjianSewa(tanggalBerakhir: picked);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    SuccessSnackBar.show(context, 'Sewa dinonaktifkan.');
  }

  Future<void> _editSewa() async {
    final perjanjian = _vm.perjanjian;
    if (perjanjian == null) return;
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (_) => EditSewaDialog(
        perjanjian: perjanjian,
        onSimpan: ({namaPemberiSewa, identitasMobil, catatan}) =>
            _vm.editPerjanjian(
              namaPemberiSewa: namaPemberiSewa,
              identitasMobil: identitasMobil,
              catatan: catatan,
            ),
      ),
    );
    if (berhasil != true || !mounted) return;
    SuccessSnackBar.show(context, 'Sewa diperbarui.');
  }

  Future<void> _ubahTarif() async {
    final perjanjian = _vm.perjanjian;
    if (perjanjian == null || !perjanjian.aktif) return;
    final kewajiban = await _vm.ambilKewajiban();
    if (!mounted) return;
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (_) => UbahTarifDialog(
        perjanjian: perjanjian,
        kewajiban: kewajiban,
        hariIni: _vm.hariIni,
        onSimpan: (tarifBaru, tanggalBerlaku) =>
            _vm.ubahTarif(tarifBaru: tarifBaru, tanggalBerlaku: tanggalBerlaku),
      ),
    );
    if (berhasil != true || !mounted) return;
    SuccessSnackBar.show(context, 'Tarif berhasil diubah.');
  }

  String? _pesanIzin;
  bool _izinPermanen = false;
  bool _memintaIzin = false;

  Future<void> _togglePengingat(bool value) async {
    if (_memintaIzin) return;
    if (value) {
      _memintaIzin = true;
      final status = await widget._izin.minta();
      _memintaIzin = false;
      if (!mounted) return;
      if (status != StatusIzinNotifikasi.diizinkan) {
        setState(() {
          _pesanIzin =
              'Izin notifikasi ditolak. Pengingat tidak dapat diaktifkan.';
          _izinPermanen = status == StatusIzinNotifikasi.ditolakPermanen;
        });
        return;
      }
      setState(() {
        _pesanIzin = null;
        _izinPermanen = false;
      });
    } else {
      setState(() {
        _pesanIzin = null;
        _izinPermanen = false;
      });
    }

    final p = _vm.pengaturan;
    final error = await _vm.aturPengingat(
      aktif: value,
      jam: p?.jam ?? 8,
      menit: p?.menit ?? 0,
    );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    SuccessSnackBar.show(context, 'Pengingat diperbarui.');
  }

  Future<void> _pilihWaktuPengingat(TimeOfDay picked) async {
    final error = await _vm.aturPengingat(
      aktif: _vm.pengaturan?.aktif ?? false,
      jam: picked.hour,
      menit: picked.minute,
    );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    SuccessSnackBar.show(context, 'Pengingat diperbarui.');
  }

  void _bukaTentang() {
    showLicensePage(
      context: context,
      applicationName: 'KasSewa',
      applicationVersion: AppInfo.versi,
    );
  }

  Future<void> _eksporBackup() async {
    try {
      final backup = await widget.service.eksporBackup();
      await widget._gateway.simpanBackup(backup);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const ExcludeSemantics(child: Icon(Icons.check_circle_outline)),
              const SizedBox(width: AppSpacing.sm),
              Text('Backup diekspor: ${backup.versi}'),
            ],
          ),
          duration: AppMotion.snackBar,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_pesanRamah(e))));
    }
  }

  Future<void> _imporBackup() async {
    try {
      final picked = await widget._gateway.pilihFileBackup();
      if (picked == null) return;
      final trimmed = picked.trim();
      String content;
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        content = picked;
      } else {
        content = await File(picked).readAsString();
      }
      BackupData backup;
      try {
        backup = BackupData.fromJsonString(content);
      } catch (_) {
        throw const FormatException('File backup tidak valid.');
      }
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Impor Backup'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Versi: ${backup.versi}'),
              Text('Kewajiban: ${backup.kewajiban.length}'),
              Text('Pembayaran: ${backup.pembayaran.length}'),
              Text('Penyesuaian: ${backup.penyesuaian.length}'),
              Text('Bukti foto: ${backup.buktiFoto.length}'),
              const SizedBox(height: AppSpacing.sm),
              const Text('Seluruh data saat ini akan diganti.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Impor'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await widget.service.imporBackup(backup);
      await _vm.muat(tampilkanLoading: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const ExcludeSemantics(child: Icon(Icons.check_circle_outline)),
              const SizedBox(width: AppSpacing.sm),
              Text('Backup berhasil diimpor: ${backup.versi}'),
            ],
          ),
          duration: AppMotion.snackBar,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_pesanRamah(e))));
    }
  }

  static String _pesanRamah(Object error) {
    if (error is ArgumentError) {
      final message = error.message;
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
      return 'Data tidak valid.';
    }
    if (error is StateError) {
      return error.message;
    }
    if (error is FormatException) {
      return 'File backup tidak valid.';
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final theme = Theme.of(context);
    if (_vm.loading && _vm.perjanjian == null) {
      return const LoadingView(message: 'Memuat Pengaturan...');
    }
    if (_vm.loadError != null && _vm.perjanjian == null) {
      return ErrorRetry(details: _vm.loadError, onRetry: _vm.muat);
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (_vm.loadError != null) ...[
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _vm.loadError!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _vm.muat,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        _buildPerjanjianSection(),
        const SizedBox(height: AppSpacing.lg),
        _buildPengingatSection(),
        const SizedBox(height: AppSpacing.lg),
        _buildDataSection(),
        const SizedBox(height: AppSpacing.lg),
        _buildTentangSection(),
      ],
    );
  }

  Widget _buildTentangSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            title: const Text('Tentang'),
            trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
            onTap: _bukaTentang,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: Text(
            'Versi ${AppInfo.versi}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerjanjianSection() {
    final perjanjian = _vm.perjanjian;
    return SectionCard(
      title: 'Sewa',
      child: perjanjian == null
          ? const Text('Belum ada Perjanjian Sewa.')
          : _buildIsiPerjanjian(perjanjian),
    );
  }

  Widget _buildIsiPerjanjian(PerjanjianSewa perjanjian) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Status',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            _StatusPerjanjian(aktif: perjanjian.aktif),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _baris('Mulai', formatTanggal(perjanjian.tanggalMulai)),
        if (perjanjian.tanggalBerakhir != null)
          _baris('Berakhir', formatTanggal(perjanjian.tanggalBerakhir!)),
        _baris(
          'Tarif',
          '${formatRupiah(perjanjian.tarifPerPeriode)} / Periode Sewa',
          amount: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: _editSewa,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Sewa'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: perjanjian.aktif ? _ubahTarif : null,
          icon: const Icon(Icons.price_change_outlined),
          label: const Text('Ubah Tarif'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: perjanjian.aktif ? _nonaktifkan : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
          icon: const Icon(Icons.event_busy_outlined),
          label: const Text('Nonaktifkan Sewa'),
        ),
        if (!perjanjian.aktif) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Sewa sudah nonaktif. Data hanya dapat dilihat; tidak ada reaktivasi.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPengingatSection() {
    final p = _vm.pengaturan;
    final aktif = p?.aktif ?? false;
    final jam = p?.jam ?? 8;
    final menit = p?.menit ?? 0;
    return SectionCard(
      title: 'Pengingat',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Aktifkan'),
            value: aktif,
            onChanged: _togglePengingat,
          ),
          TimeField(
            label: 'Waktu',
            value: TimeOfDay(hour: jam, minute: menit),
            onChanged: _pilihWaktuPengingat,
          ),
          if (_pesanIzin != null) ...[
            const SizedBox(height: AppSpacing.sm),
            InlineError(_pesanIzin!),
            if (_izinPermanen) ...[
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: widget._izin.bukaPengaturanSistem,
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Buka pengaturan sistem'),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDataSection() {
    return SectionCard(
      title: 'Data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _eksporBackup,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Ekspor Backup'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _imporBackup,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Impor Backup'),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String value, {bool amount = false}) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final valueStyle = amount
        ? AppTypography.tabularFigures(
            theme.textTheme.bodyMedium ?? const TextStyle(),
          )
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.lg * 7,
            child: Text(label, style: labelStyle),
          ),
          Expanded(child: Text(value, style: valueStyle)),
        ],
      ),
    );
  }
}

class _NoopBackupFileGateway implements BackupFileGateway {
  const _NoopBackupFileGateway();

  @override
  Future<String?> pilihFileBackup() async => null;

  @override
  Future<void> simpanBackup(BackupData backup) async {}
}

class _StatusPerjanjian extends StatelessWidget {
  const _StatusPerjanjian({required this.aktif});

  final bool aktif;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: 'Status Sewa: ${aktif ? 'Aktif' : 'Nonaktif'}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: aktif
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Text(
          aktif ? 'Aktif' : 'Nonaktif',
          style: theme.textTheme.labelSmall?.copyWith(
            color: aktif ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
