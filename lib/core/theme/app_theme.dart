import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.pureWhite,
    extensions: const [AppTypography.standard],
  );
}
