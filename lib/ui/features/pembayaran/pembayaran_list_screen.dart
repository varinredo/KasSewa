import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pembayaran.dart';
import '../../../domain/services/kassewa_service.dart';
import '../../core/formatters.dart';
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

  Future<void> _catatPembayaran() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentScreen(service: widget.service),
      ),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pembayaran')),
      body: SafeArea(child: _buildBody()),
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
        onCta: _catatPembayaran,
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final p = _items[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatTanggal(p.tanggalBayar),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('Nominal: ${formatRupiah(p.nominal)}'),
                  Text('Teralokasi: ${formatRupiah(p.totalDialokasikan)}'),
                  Text('Sisa: ${formatRupiah(p.sisaBelumDialokasikan)}'),
                  if (p.catatan != null) Text('Catatan: ${p.catatan}'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PaymentScreen(
                                service: widget.service,
                                pembayaran: p,
                              ),
                            ),
                          );
                          _muat();
                        },
                        child: const Text('Edit'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await widget.service.hapusPembayaran(id: p.id);
                          _muat();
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
