import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Shared circular icon badge used on password recovery screens.
class AuthIconBadge extends StatelessWidget {
  final IconData icon;

  const AuthIconBadge({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.softSurface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 22, color: AppColors.inkBlack),
    );
  }
}

