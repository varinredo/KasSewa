import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadius {
  static const double card = 12;
  static const double dialog = 16;
  static const double button = 12;
  static const double input = 12;
  static const double chip = 999;
  static const double control = 4;
}

abstract final class AppMotion {
  static const Duration statusTransition = Duration(milliseconds: 200);
  static const Duration expand = Duration(milliseconds: 220);
  static const Duration snackBar = Duration(seconds: 3);
  static const Curve expandCurve = Curves.easeOutCubic;

  /// MOT-04/A11Y-10: semua durasi menjadi nol saat reduce motion aktif.
  static Duration hormati(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}

abstract final class AppTypography {
  static TextStyle tabularFigures(TextStyle style) {
    return style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  }
}
