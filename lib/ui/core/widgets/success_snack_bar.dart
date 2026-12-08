import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// SnackBar sukses dengan ikon centang dan durasi 3 detik (MOT-05, CMP-13).
abstract final class SuccessSnackBar {
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: AppMotion.snackBar,
          content: Row(
            children: [
              const ExcludeSemantics(child: Icon(Icons.check_circle_outline)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
