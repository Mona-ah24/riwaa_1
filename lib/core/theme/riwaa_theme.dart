import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

abstract final class RiwaaColors {
  static const paper = AppColors.background;
  static const ink = AppColors.ink;
  static const green = AppColors.green;
  static const sage = AppColors.sage;
  static const gold = AppColors.bronzeLight;
}

extension RiwaaContext on BuildContext {
  ThemeData get ui => Theme.of(this);
  bool get isDark => ui.brightness == Brightness.dark;
  Color get ink => ui.colorScheme.onSurface;
  Color get muted => ui.colorScheme.onSurfaceVariant;
  Color get tint => ui.colorScheme.primary.withValues(alpha: .12);
  Color get line => ui.colorScheme.outlineVariant;
  Color get brand => ui.colorScheme.primary;
}
