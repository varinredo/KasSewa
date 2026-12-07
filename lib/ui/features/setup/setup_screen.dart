import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/services/clock.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/content_width.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/success_snack_bar.dart';
import '../../core/widgets/time_field.dart';
import 'setup_view_model.dart';

/// Onboarding tiga langkah: Sewa, Tarif, Pengingat (DESIGN.md §6.1).
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.service,
    required this.onSelesai,
    this.clock,
    this.mintaIzinNotifikasi,
  });

  final KasSewaService service;
  final VoidCallback onSelesai;
  final Clock? clock;

  /// Seam izin notifikasi; default memakai platform. Test menyuntikkan hasil
  /// palsu untuk mensimulasikan izin ditolak (SCR-03).
  final Future<bool> Function()? mintaIzinNotifikasi;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final SetupViewModel _vm;
  final _tarifController = TextEditingController();
  final _mobilController = TextEditingController();
  final _pemberiSewaController = TextEditingController();
  final _plugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _vm = SetupViewModel(service: widget.service, clock: widget.clock);
    _vm.addListener(_onChange);
    _tarifController.text = formatRibuan(_vm.tarifPerPeriode);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _vm.dispose();
    _tarifController.dispose();
    _mobilController.dispose();
    _pemberiSewaController.dispose();
    super.dispose();
  }

  void _lanjut() {
    if (_vm.langkah == 1) {
      _vm.setTarifPerPeriode(parseRupiah(_tarifController.text) ?? 0);
    }
    _vm.lanjut();
  }

  Future<bool> _mintaIzin() async {
    final custom = widget.mintaIzinNotifikasi;
    if (custom != null) return custom();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return true;
      return await android.requestNotificationsPermission() ?? true;
    } catch (_) {
      // Platform tidak tersedia: jangan menghalangi alur inti.
      return true;
    }
  }

  Future<void> _mulai() async {
    if (_vm.saving) return;
    if (_vm.pengingatAktif) {
      final granted = await _mintaIzin();
      if (!mounted) return;
      if (!granted) {
        _vm.catatIzinDitolak();
        return;
      }
    }

    final ok = await _vm.simpan();
    if (!ok || !mounted) return;
    SuccessSnackBar.show(context, 'Sewa dibuat');
    widget.onSelesai();
  }

  Future<void> _lewati() async {
    _vm.lewatiPengingat();
    await _mulai();
  }

  Future<void> _konfirmasiBuang() async {
    final buang = await ConfirmDialog.show(
      context,
      title: 'Buang pengisian?',
      message: 'Data belum tersimpan.',
      confirmLabel: 'Buang',
      destructive: true,
    );
    if (buang && mounted) Navigator.of(context).pop();
  }

  void _kembali() {
    if (!_vm.adaPerubahan) {
      Navigator.of(context).pop();
      return;
    }
    _konfirmasiBuang();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_vm.adaPerubahan,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _konfirmasiBuang();
      },
      child: Scaffold(
        body: SafeArea(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(top: AppSpacing.lg),
                      children: [_buildLangkah(context)],
                    ),
                  ),
                  _buildAksi(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Kembali',
          onPressed: _kembali,
          icon: const Icon(Icons.arrow_back),
        ),
        Expanded(child: _ProgressDots(aktif: _vm.langkah)),
        if (_vm.langkah == SetupViewModel.jumlahLangkah - 1)
          TextButton(onPressed: _lewati, child: const Text('Lewati'))
        else
          const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildLangkah(BuildContext context) {
    return switch (_vm.langkah) {
      0 => _buildLangkahSewa(context),
      1 => _buildLangkahTarif(context),
      _ => _buildLangkahPengingat(context),
    };
  }

  Widget _buildIlustrasi(
    BuildContext context,
    IconData icon,
    String judul,
    String subjudul,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 64, color: theme.colorScheme.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          subjudul,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLangkahSewa(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIlustrasi(
          context,
          Icons.directions_car_outlined,
          'Sewa mobilmu',
          'Isi data dasar dulu.',
        ),
        const SizedBox(height: AppSpacing.xl),
        DateField(
          label: 'Tanggal mulai *',
          value: _vm.tanggalMulai,
          lastDate: _vm.hariIni,
          onChanged: _vm.setTanggalMulai,
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _mobilController,
          decoration: const InputDecoration(labelText: 'Identitas mobil'),
          onChanged: _vm.setIdentitasMobil,
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _pemberiSewaController,
          decoration: const InputDecoration(labelText: 'Pemberi sewa'),
          onChanged: _vm.setNamaPemberiSewa,
        ),
      ],
    );
  }

  Widget _buildLangkahTarif(BuildContext context) {
    final theme = Theme.of(context);
    final mulai = _vm.tanggalMulai;
    final akhir = _vm.akhirPeriodePertama;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIlustrasi(
          context,
          Icons.payments_outlined,
          'Tarif sewa',
          'Tarif per Periode',
        ),
        const SizedBox(height: AppSpacing.xl),
        MoneyField(
          controller: _tarifController,
          label: 'Tarif per Periode',
          onChanged: (value) => _vm.setTarifPerPeriode(value ?? 0),
        ),
        if (mulai != null && akhir != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            '7 hari pertama: ${_rentangTanggal(mulai, akhir)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLangkahPengingat(BuildContext context) {
    final theme = Theme.of(context);
    final catchUp = _vm.jumlahPeriodeCatchUp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIlustrasi(
          context,
          Icons.notifications_outlined,
          'Pengingat',
          'Ingatkan saat Tagihan jatuh tempo.',
        ),
        const SizedBox(height: AppSpacing.xl),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Aktifkan pengingat'),
          value: _vm.pengingatAktif,
          onChanged: _vm.setPengingatAktif,
        ),
        TimeField(
          label: 'Jam pengingat',
          value: TimeOfDay(hour: _vm.jamPengingat, minute: _vm.menitPengingat),
          onChanged: _vm.pengingatAktif
              ? (jam) => _vm.setJamPengingat(jam.hour, jam.minute)
              : null,
        ),
        if (catchUp > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            '$catchUp Periode · total ${formatRupiah(_vm.totalCatchUp)}',
            style: AppTypography.tabularFigures(
              theme.textTheme.bodyMedium ?? const TextStyle(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAksi(BuildContext context) {
    final terakhir = _vm.langkah == SetupViewModel.jumlahLangkah - 1;
    final pesan = _vm.pesanError;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pesan != null) ...[
            InlineError(pesan),
            const SizedBox(height: AppSpacing.sm),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _vm.saving ? null : (terakhir ? _mulai : _lanjut),
              child: _vm.saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(terakhir ? 'Mulai' : 'Lanjut'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.aktif});

  final int aktif;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Langkah ${aktif + 1} dari ${SetupViewModel.jumlahLangkah}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < SetupViewModel.jumlahLangkah; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Container(
                  width: AppSpacing.sm,
                  height: AppSpacing.sm,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == aktif
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _rentangTanggal(DateTime mulai, DateTime selesai) {
  if (mulai.year == selesai.year && mulai.month == selesai.month) {
    return '${mulai.day}–${formatTanggal(selesai)}';
  }
  return '${formatTanggal(mulai)} – ${formatTanggal(selesai)}';
}
