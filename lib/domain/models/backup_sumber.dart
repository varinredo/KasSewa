/// Sumber backup yang belum dipulihkan fotonya.
///
/// [backup] berisi payload yang sudah didekode; [arsip] berisi byte arsip
/// mentah (zip) bila backup berasal dari arsip, atau null untuk JSON polos.
library;

import 'backup_data.dart';

class BackupSumber {
  const BackupSumber({required this.backup, this.arsip});

  final BackupData backup;
  final List<int>? arsip;
}
