import '../../../domain/models/penyesuaian.dart';

const String labelTipePotongan = 'Potongan';
const String labelTipeBiayaTambahan = 'Biaya Tambahan';

String labelTipePenyesuaian(TipePenyesuaian tipe) => switch (tipe) {
  TipePenyesuaian.potongan => labelTipePotongan,
  TipePenyesuaian.biayaTambahan => labelTipeBiayaTambahan,
};
