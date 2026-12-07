import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Tema KasSewa tunggal.
///
/// Semua warna, tipografi, radius, dan elevasi UI berasal dari sini atau dari
/// `tokens.dart` (DESIGN.md §3). Widget tidak menetapkan style sendiri.
abstract final class KasSewaTheme {
  static const Color seed = Color(0xFF006A60);
  static const String _fontFamily = 'Manrope';

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = _colorScheme(brightness);
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: _fontFamily,
    );
    final text = _textTheme(
      base.typography
          .geometryThemeFor(ScriptCategory.englishLike)
          .merge(base.textTheme),
      scheme,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );
    final buttonTextStyle = text.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surface,
        shadowColor: scheme.outlineVariant,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
        titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        modalBackgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: scheme.surface,
        elevation: 0,
        modalElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.dialog),
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
        headerBackgroundColor: scheme.primaryContainer,
        headerForegroundColor: scheme.onPrimaryContainer,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          shape: buttonShape,
          textStyle: buttonTextStyle,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          shape: buttonShape,
          textStyle: buttonTextStyle,
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          textStyle: buttonTextStyle,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          textStyle: buttonTextStyle,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 2,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: _inputBorder(scheme.outlineVariant),
        enabledBorder: _inputBorder(scheme.outlineVariant),
        focusedBorder: _inputBorder(scheme.primary, width: 2),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 2),
        disabledBorder: _inputBorder(scheme.outlineVariant),
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: scheme.primary),
        helperStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: text.bodyMedium?.copyWith(color: scheme.error),
        prefixStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        suffixStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        iconColor: scheme.onSurfaceVariant,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        secondarySelectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerHigh,
        labelStyle: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: text.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        elevation: 0,
        pressElevation: 0,
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.onInverseSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        side: BorderSide(color: scheme.outline),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerLowest;
        }),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outline;
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        textStyle: text.labelSmall?.copyWith(color: scheme.onInverseSurface),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.2),
        selectionHandleColor: scheme.primary,
      ),
    );
  }

  /// Skema lengkap dari seed teal, lalu peran tabel §3.1 menimpa hasil generate.
  static ColorScheme _colorScheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final gelap = brightness == Brightness.dark;
    return base.copyWith(
      primary: gelap ? const Color(0xFF4FD8C4) : const Color(0xFF006A60),
      onPrimary: gelap ? const Color(0xFF003731) : const Color(0xFFFFFFFF),
      primaryContainer: gelap
          ? const Color(0xFF005048)
          : const Color(0xFF9FF2E4),
      onPrimaryContainer: gelap
          ? const Color(0xFF9FF2E4)
          : const Color(0xFF00201C),
      tertiary: gelap ? const Color(0xFFADCAE6) : const Color(0xFF456179),
      tertiaryContainer: gelap
          ? const Color(0xFF294B61)
          : const Color(0xFFC8E6FF),
      error: gelap ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      errorContainer: gelap ? const Color(0xFF93000A) : const Color(0xFFFFDAD6),
      surface: gelap ? const Color(0xFF0E1513) : const Color(0xFFF5FAF7),
      surfaceContainerLowest: gelap
          ? const Color(0xFF090F0D)
          : const Color(0xFFFFFFFF),
      surfaceContainerLow: gelap
          ? const Color(0xFF171D1B)
          : const Color(0xFFFFFFFF),
      surfaceContainer: gelap
          ? const Color(0xFF1A211F)
          : const Color(0xFFEFF5F1),
      surfaceContainerHigh: gelap
          ? const Color(0xFF252B29)
          : const Color(0xFFE9EFEB),
      surfaceContainerHighest: gelap
          ? const Color(0xFF303734)
          : const Color(0xFFDEE4E0),
      onSurface: gelap ? const Color(0xFFDEE4E0) : const Color(0xFF171D1B),
      onSurfaceVariant: gelap
          ? const Color(0xFFBEC9C5)
          : const Color(0xFF3F4946),
      outline: gelap ? const Color(0xFF89938F) : const Color(0xFF6F7975),
      outlineVariant: gelap ? const Color(0xFF3F4946) : const Color(0xFFBEC9C5),
      inverseSurface: gelap ? const Color(0xFFDEE4E0) : const Color(0xFF2B3230),
      onInverseSurface: gelap
          ? const Color(0xFF2B3230)
          : const Color(0xFFECF2EE),
    );
  }

  /// Empat peran teks §3.2. Geometri Material 3 (28/16/14/11) dipakai lalu
  /// semua peran lain dipetakan ke salah satunya agar tidak ada ukuran atau
  /// weight kelima yang bocor ke UI.
  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    final hero = AppTypography.tabularFigures(
      base.headlineMedium!.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
    final judul = base.titleMedium!.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final body = base.bodyMedium!.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w400,
    );
    final label = base.labelSmall!.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w600,
    );

    return TextTheme(
      displayLarge: hero,
      displayMedium: hero,
      displaySmall: hero,
      headlineLarge: hero,
      headlineMedium: hero,
      headlineSmall: hero,
      titleLarge: judul,
      titleMedium: judul,
      titleSmall: judul,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: body,
      labelLarge: label,
      labelMedium: label,
      labelSmall: label,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
