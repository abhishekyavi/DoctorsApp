import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF0B1B3F);
  static const primary = Color(0xFF2B7DE9);
  static const primaryDark = Color(0xFF1A56B8);
  static const primaryLight = Color(0xFF4FC3F7);
  static const aqua = Color(0xFF2EC4B6);
  static const coral = Color(0xFFFF7A59);
  static const violet = Color(0xFF7C5CFF);
  static const amber = Color(0xFFF4A261);
  static const success = Color(0xFF22A06B);
  static const star = Color(0xFFFFB400);
  static const grey = Color(0xFF8A94A6);

  static const avatarPalette = [
    Color(0xFF2B7DE9),
    Color(0xFF7C5CFF),
    Color(0xFF2EC4B6),
    Color(0xFFFF7A59),
    Color(0xFFF4A261),
    Color(0xFFE5508C),
    Color(0xFF3BB273),
    Color(0xFF5A6ACF),
  ];

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, violet],
  );
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Room under scrolling content for the floating navigation bar.
  static const double navBarClearance = 120;
}

abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;
}

/// Colors that change between light and dark mode.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.canvas,
    required this.outerCanvas,
    required this.card,
    required this.border,
    required this.muted,
    required this.textPrimary,
    required this.textSecondary,
    required this.headerGradient,
    required this.shadow,
  });

  final bool isDark;
  final Color canvas;

  /// Background around the phone-width column on wide screens.
  final Color outerCanvas;
  final Color card;
  final Color border;

  /// Subtle fill for inputs, skeletons and inactive pills.
  final Color muted;
  final Color textPrimary;
  final Color textSecondary;
  final LinearGradient headerGradient;
  final List<BoxShadow> shadow;

  static const light = AppPalette(
    isDark: false,
    canvas: Color(0xFFF5F7FB),
    outerCanvas: Color(0xFFE7ECF5),
    card: Colors.white,
    border: Color(0xFFE6EBF2),
    muted: Color(0xFFEFF3F9),
    textPrimary: Color(0xFF172437),
    textSecondary: Color(0xFF66768A),
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0B1B3F), Color(0xFF173A8A), Color(0xFF2B7DE9)],
    ),
    shadow: [
      BoxShadow(
          color: Color(0x0F0B1B3F), blurRadius: 24, offset: Offset(0, 10)),
      BoxShadow(color: Color(0x080B1B3F), blurRadius: 4, offset: Offset(0, 1)),
    ],
  );

  static const dark = AppPalette(
    isDark: true,
    canvas: Color(0xFF070F24),
    outerCanvas: Color(0xFF040915),
    card: Color(0xFF111C36),
    border: Color(0xFF1F2C4D),
    muted: Color(0xFF18264A),
    textPrimary: Color(0xFFEAF0FA),
    textSecondary: Color(0xFF8F9BB3),
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0B1B3F), Color(0xFF13286A), Color(0xFF3A4FD8)],
    ),
    shadow: [
      BoxShadow(
          color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10)),
    ],
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  TextTheme get text => Theme.of(this).textTheme;
}

abstract final class AppTheme {
  static const double maxContentWidth = 480;

  static ThemeData light() => _build(AppPalette.light);

  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeData _build(AppPalette p) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.aqua,
      tertiary: AppColors.violet,
      error: AppColors.coral,
      surface: p.card,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: p.canvas,
      extensions: [p],
    );
    const tabular = [FontFeature.tabularFigures()];
    final textTheme = base.textTheme
        .apply(bodyColor: p.textPrimary, displayColor: p.textPrimary)
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 34,
            color: p.textPrimary,
            fontFeatures: tabular,
            letterSpacing: -0.5,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
            letterSpacing: -0.3,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
            letterSpacing: -0.3,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textPrimary,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textPrimary,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textPrimary,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            color: p.textSecondary,
            height: 1.45,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            color: p.textSecondary,
            fontFeatures: tabular,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: tabular,
          ),
        );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: p.border),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    const buttonText = TextStyle(
      fontFamily: 'Poppins',
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        prefixIconColor: p.textSecondary,
        hintStyle: TextStyle(color: p.textSecondary),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: p.border),
          backgroundColor: p.card,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: p.card,
        side: BorderSide(color: p.border),
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: p.textPrimary,
        ),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.isDark ? const Color(0xFF22325C) : p.textPrimary,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.primary : null,
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, space: 1),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: p.textSecondary,
        indicatorColor: AppColors.primary,
        dividerColor: p.border,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }
}
