import 'package:flutter/material.dart';

/// Semantic tinted colors for dashboard summary surfaces matching the navy/slate theme.
@immutable
class AppSummaryColors extends ThemeExtension<AppSummaryColors> {
  const AppSummaryColors({
    required this.totalContainer,
    required this.totalAccent,
    required this.givenContainer,
    required this.givenAccent,
    required this.notGivenContainer,
    required this.notGivenAccent,
  });

  final Color totalContainer;
  final Color totalAccent;
  final Color givenContainer;
  final Color givenAccent;
  final Color notGivenContainer;
  final Color notGivenAccent;

  static const light = AppSummaryColors(
    totalContainer: Color(0xFFEBF1F6),
    totalAccent: Color(0xFF0F3460),
    givenContainer: Color(0xFFE8F8EE),
    givenAccent: Color(0xFF15803D),
    notGivenContainer: Color(0xFFFFF3E0),
    notGivenAccent: Color(0xFFD97706),
  );

  static const dark = AppSummaryColors(
    totalContainer: Color(0xFF1A2942),
    totalAccent: Color(0xFFBFD4F2),
    givenContainer: Color(0xFF132D20),
    givenAccent: Color(0xFF6EE7B7),
    notGivenContainer: Color(0xFF332312),
    notGivenAccent: Color(0xFFFBBF24),
  );

  @override
  AppSummaryColors copyWith({
    Color? totalContainer,
    Color? totalAccent,
    Color? givenContainer,
    Color? givenAccent,
    Color? notGivenContainer,
    Color? notGivenAccent,
  }) {
    return AppSummaryColors(
      totalContainer: totalContainer ?? this.totalContainer,
      totalAccent: totalAccent ?? this.totalAccent,
      givenContainer: givenContainer ?? this.givenContainer,
      givenAccent: givenAccent ?? this.givenAccent,
      notGivenContainer: notGivenContainer ?? this.notGivenContainer,
      notGivenAccent: notGivenAccent ?? this.notGivenAccent,
    );
  }

  @override
  AppSummaryColors lerp(ThemeExtension<AppSummaryColors>? other, double t) {
    if (other is! AppSummaryColors) return this;
    return AppSummaryColors(
      totalContainer: Color.lerp(totalContainer, other.totalContainer, t)!,
      totalAccent: Color.lerp(totalAccent, other.totalAccent, t)!,
      givenContainer: Color.lerp(givenContainer, other.givenContainer, t)!,
      givenAccent: Color.lerp(givenAccent, other.givenAccent, t)!,
      notGivenContainer: Color.lerp(
        notGivenContainer,
        other.notGivenContainer,
        t,
      )!,
      notGivenAccent: Color.lerp(notGivenAccent, other.notGivenAccent, t)!,
    );
  }
}

/// Material 3 light and dark theme definitions matching the deep-navy UI palette.
abstract final class AppTheme {
  static const Color navyPrimary = Color(0xFF0F3460);
  static const Color _lightScaffoldBg = Color(0xFFF8FAFC);
  static const Color _lightCardBorder = Color(0xFFE2E8F0);
  static const Color _lightNavIndicator = Color(0xFFDCE6F2);
  static const Color splashBackground = Color(0xFFFEF8EC);

  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: navyPrimary,
      brightness: Brightness.light,
    );
    final colorScheme = baseScheme.copyWith(
      primary: navyPrimary,
      onPrimary: Colors.white,
      surface: Colors.white,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF1F5F9),
      surfaceContainerHighest: const Color(0xFFEBF1F6),
      outlineVariant: _lightCardBorder,
      secondaryContainer: _lightNavIndicator,
      onSecondaryContainer: navyPrimary,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _lightScaffoldBg,
      summaryColors: AppSummaryColors.light,
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: navyPrimary,
      brightness: Brightness.dark,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      summaryColors: AppSummaryColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required AppSummaryColors summaryColors,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      extensions: [summaryColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.brightness == Brightness.light
            ? navyPrimary
            : colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colorScheme.brightness == Brightness.light
              ? navyPrimary
              : colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
