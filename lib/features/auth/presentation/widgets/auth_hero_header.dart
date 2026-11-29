import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Shared editorial eyebrow, serif headline, and subtitle block across Auth screens.
class AuthHeroHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final bool isDark;

  const AuthHeroHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? AppColors.warmIvory : const Color(0xFF151515);
    final secondaryColor = isDark
        ? AppColors.textSecondary
        : const Color(0xFF666663);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: secondaryColor,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'InstrumentSerif',
            fontSize: 48,
            height: 1.0,
            letterSpacing: -0.5,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.45,
            color: secondaryColor,
          ),
        ),
      ],
    );
  }
}

