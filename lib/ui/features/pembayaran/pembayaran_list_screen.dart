import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pembayaran.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/loading_view.dart';
import '../payment/payment_screen.dart';

class PembayaranListScreen extends StatefulWidget {
  const PembayaranListScreen({super.key, required this.service});

  final KasSewaService service;

  @override
  State<PembayaranListScreen> createState() => _PembayaranListScreenState();
}

class _PembayaranListScreenState extends State<PembayaranListScreen> {
  List<Pembayaran> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.service.ambilRiwayatPembayaran();
      setState(() => _items = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _bukaForm({Pembayaran? pembayaran}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PaymentScreen(service: widget.service, pembayaran: pembayaran),
      ),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pembayaran')),
      body: SafeArea(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Catat Pembayaran',
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Memuat Pembayaran...');
    }
    if (_error != null) {
      return ErrorRetry(
        message: 'Gagal memuat Pembayaran.',
        details: _error,
        onRetry: _muat,
      );
    }
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.payments_outlined,
        title: 'Belum ada Pembayaran',
        description:
            'Catat Pembayaran untuk mulai mencatat riwayat pembayaran.',
        ctaLabel: 'Catat Pembayaran',
        onCta: () => _bukaForm(),
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final p = _items[i];
          final theme = Theme.of(context);
          final nominalStyle = AppTypography.tabularFigures(
            theme.textTheme.bodyMedium ?? const TextStyle(),
          );
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatTanggal(p.tanggalBayar),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Nominal: ${formatRupiah(p.nominal)}',
                    style: nominalStyle,
                  ),
                  Text(
                    'Teralokasi: ${formatRupiah(p.totalDialokasikan)}',
                    style: nominalStyle,
                  ),
                  Text(
                    'Sisa: ${formatRupiah(p.sisaBelumDialokasikan)}',
                    style: nominalStyle,
                  ),
                  if (p.catatan != null) Text('Catatan: ${p.catatan}'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _bukaForm(pembayaran: p),
                        child: const Text('Edit'),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        onPressed: () async {
                          final yakin = await ConfirmDialog.show(
                            context,
                            title: 'Hapus Pembayaran?',
                            message: 'Pembayaran ini beserta alokasinya akan dihapus. Tindakan ini tidak dapat dibatalkan.',
                            confirmLabel: 'Hapus',
                            destructive: true,
                          );
                          if (!yakin) return;
                          await widget.service.hapusPembayaran(id: p.id);
                          if (mounted) await _muat();
                        },
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
