import 'package:flutter/material.dart';

/// خطوط التطبيق.
abstract final class AppFonts {
  /// خط الواجهة كما في التصاميم المعتمدة.
  static const ui = 'IBM Plex Sans Arabic';

  /// خط نص المصحف والتلاوة.
  static const quran = 'Amiri Quran';

  static const fallback = <String>['Noto Naskh Arabic', 'Roboto'];
}

abstract final class AppColors {
  static const background = Color(0xFFFAFBF9);
  static const ink = Color(0xFF0C2928);
  static const green = Color(0xFF17423C);
  static const sage = Color(0xFF78948A);
  static const secondary = Color(0xFF747A73);
  // أغمق من secondary لتحقيق تباين النص الصغير
  static const secondaryText = Color(0xFF656B64);
  static const bronzeLight = Color(0xFFC1A477);
  static const bronze = Color(0xFFA98250);
  static const onBronze = Color(0xFF071A19);
}

abstract final class AppTheme {
  static final light = _build(
    Brightness.light,
    surface: AppColors.background,
    card: Colors.white,
    text: AppColors.ink,
    muted: AppColors.secondaryText,
    accent: AppColors.green,
    onAccent: Colors.white,
  );

  // مشتق من الهوية؛ لا يوجد نموذج داكن معتمد
  static final dark = _build(
    Brightness.dark,
    surface: const Color(0xFF071A19),
    card: const Color(0xFF0F2B28),
    text: const Color(0xFFEEF3EF),
    muted: const Color(0xFFA9BAB3),
    accent: const Color(0xFFA9C4BA),
    onAccent: const Color(0xFF071A19),
  );

  static ThemeData _build(
    Brightness brightness, {
    required Color surface,
    required Color card,
    required Color text,
    required Color muted,
    required Color accent,
    required Color onAccent,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.green,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: onAccent,
      secondaryContainer: accent,
      onSecondaryContainer: onAccent,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      outlineVariant: AppColors.bronzeLight.withValues(alpha: 0.45),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    // خط واحد لكل الشاشات: العناوين والنصوص والأزرار وشريط التنقل.
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
      fontFamilyFallback: AppFonts.fallback,
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      appBarTheme: AppBarTheme(backgroundColor: surface, foregroundColor: text),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bronze,
          foregroundColor: AppColors.onBronze,
          minimumSize: const Size(48, 52),
          shape: shape,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: accent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? onAccent : muted,
          ),
        ),
      ),
    );
  }
}
