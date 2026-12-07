import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/files/local_backup_file_gateway.dart';
import 'data/notifications/local_pengingat_scheduler.dart';
import 'data/notifications/platform_izin_notifikasi.dart';
import 'data/repositories/file_kassewa_repository.dart';
import 'domain/services/clock.dart';
import 'domain/services/kassewa_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  final repository = FileKasSewaRepository(
    filePath: '${dir.path}/kassewa_data.json',
  );
  final scheduler = LocalPengingatScheduler();
  final service = KasSewaService(
    repository: repository,
    clock: const SystemClock(),
    scheduler: scheduler,
  );

  runApp(
    KasSewaApp(
      service: service,
      gateway: const LocalBackupFileGateway(),
      izinNotifikasi: PlatformIzinNotifikasi(),
    ),
  );
}
