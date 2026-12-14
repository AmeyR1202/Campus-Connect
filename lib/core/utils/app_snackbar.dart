import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

enum AppSnackBarType { info, success, error }

extension AppSnackBarX on BuildContext {
  void showAppSnackBar(
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;

    final typo =
        Theme.of(this).extension<AppTypography>() ?? AppTypography.standard;

    final (icon, iconColor) = switch (type) {
      AppSnackBarType.info => (Icons.info_outline_rounded, AppColors.offWhite),
      AppSnackBarType.success => (
        Icons.check_circle_rounded,
        AppColors.emeraldGreen,
      ),
      AppSnackBarType.error => (
        Icons.error_outline_rounded,
        AppColors.errorRed,
      ),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.inkBlack,
          elevation: 0,
          duration: duration,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: const BorderSide(
              color: AppColors.borderGrey,
              width: AppSpacing.borderThin,
            ),
          ),
          content: Row(
            children: [
              Icon(icon, size: AppSpacing.iconSm, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: typo.bodyMuted.copyWith(
                    color: AppColors.pureWhite,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void showErrorSnackBar(String message) =>
      showAppSnackBar(message, type: AppSnackBarType.error);

  void showSuccessSnackBar(String message) =>
      showAppSnackBar(message, type: AppSnackBarType.success);
}
