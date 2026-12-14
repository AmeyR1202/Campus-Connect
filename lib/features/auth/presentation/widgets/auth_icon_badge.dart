import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Shared circular icon badge used on password recovery screens.
class AuthIconBadge extends StatelessWidget {
  final IconData icon;

  const AuthIconBadge({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final size = context.tokens.iconBadgeSize;

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.softSurface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: AppSpacing.iconMd, color: AppColors.inkBlack),
    );
  }
}

