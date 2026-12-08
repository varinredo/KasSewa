import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/catatan_servis.dart';
import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/penyesuaian.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/foto_bukti_gateway.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/status_chip.dart';
import 'servis_form_screen.dart';

/// Detail satu Catatan Servis (DESIGN.md §6.6, SCR-40).
///
/// Menampilkan semua field, foto bukti, Tagihan terkait (lewat Penyesuaian),
/// serta aksi `Edit`/`Hapus`. Saat Sewa nonaktif detail hanya bisa dibaca
/// (SCR-41).
class ServisDetailScreen extends StatefulWidget {
  const ServisDetailScreen({
    super.key,
    required this.service,
    required this.servis,
    this.fotoGateway,
  });

  final KasSewaService service;
  final CatatanServis servis;
  final FotoBuktiGateway? fotoGateway;

  @override
  State<ServisDetailScreen> createState() => _ServisDetailScreenState();
}

class _ServisDetailScreenState extends State<ServisDetailScreen> {
  late CatatanServis _servis = widget.servis;
  Penyesuaian? _penyesuaian;
  Kewajiban? _kewajiban;
  bool _readOnly = false;
  bool _loading = true;
  String? _loadError;
  String? _aksiError;

  @override
  void initState() {
    super.initState();
    _muat(tampilkanLoading: true);
  }

  Future<void> _muat({bool tampilkanLoading = false}) async {
    if (tampilkanLoading) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final dashboard = await widget.service.lihatDashboard();
      final riwayat = await widget.service.ambilRiwayatServis();
      final penyesuaian = await widget.service.ambilPenyesuaian();
      final kewajiban = await widget.service.ambilKewajiban();

      final servis = riwayat.firstWhere(
        (s) => s.id == widget.servis.id,
        orElse: () => _servis,
      );
      Penyesuaian? terkait;
      for (final p in penyesuaian) {
        if (p.servisId == servis.id) {
          terkait = p;
          break;
        }
      }
      Kewajiban? tagihan;
      if (terkait != null) {
        for (final k in kewajiban) {
          if (k.id == terkait.kewajibanId) {
            tagihan = k;
            break;
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _servis = servis;
        _penyesuaian = terkait;
        _kewajiban = tagihan;
        _readOnly = dashboard is DashboardNonaktif;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.toString());
    } finally {
      if (tampilkanLoading && mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _edit() async {
    final tersimpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ServisFormScreen(
          service: widget.service,
          servis: _servis,
          fotoGateway: widget.fotoGateway,
        ),
      ),
    );
    if (tersimpan == true && mounted) await _muat();
  }

  Future<void> _hapus() async {
    final tagihan = _kewajiban;
    final pesanStatus =
        tagihan != null && tagihan.status == StatusKewajiban.lunas
        ? 'Status Tagihan dapat berubah: Tagihan Periode ${tagihan.nomorPeriode} '
              'sudah Lunas dan bisa kembali Sebagian atau Belum Bayar. '
        : 'Status Tagihan dapat berubah. ';
    final yakin = await ConfirmDialog.show(
      context,
      title: 'Hapus Servis?',
      message:
          'Servis ${_servis.jenis} beserta Penyesuaian terkait akan dihapus. '
          '$pesanStatus'
          'Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!yakin || !mounted) return;
    try {
      await widget.service.hapusCatatanServis(first: _servis);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _aksiError = 'Gagal menghapus Servis. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Servis')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView(message: 'Memuat Servis...');
    if (_loadError != null) {
      return ErrorRetry(
        message: 'Gagal memuat Servis.',
        details: _loadError,
        onRetry: () => _muat(tampilkanLoading: true),
      );
    }
    final theme = Theme.of(context);
    final servis = _servis;
    final penyesuaian = _penyesuaian;
    final kewajiban = _kewajiban;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(servis.jenis, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${formatTanggal(servis.tanggalServis)} · ${formatRupiah(servis.biaya)}',
        ),
        if (_aksiError != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _aksiError!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (servis.keterangan != null && servis.keterangan!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Keterangan', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(servis.keterangan!),
        ],
        if (servis.buktiFoto.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Foto', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < servis.buktiFoto.length; i++)
                _FotoThumbnail(path: servis.buktiFoto[i], nomor: i + 1),
            ],
          ),
        ],
        if (kewajiban != null && penyesuaian != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Tagihan terkait', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SectionCard(
            child: Row(
              children: [
                Expanded(child: Text('Periode ${kewajiban.nomorPeriode}')),
                const SizedBox(width: AppSpacing.sm),
                StatusChip(status: kewajiban.status),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: MoneyText(
                    penyesuaian.nominal,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (!_readOnly) ...[
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _edit,
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: _hapus,
                  child: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FotoThumbnail extends StatelessWidget {
  const _FotoThumbnail({required this.path, required this.nomor});

  static const double _ukuran = 64;

  final String path;
  final int nomor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Foto bukti $nomor',
      image: true,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: SizedBox.square(
            dimension: _ukuran,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(
                  Icons.broken_image_outlined,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
