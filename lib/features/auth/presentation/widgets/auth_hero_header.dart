import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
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
    final tokens = context.tokens;
    final typo = context.typo;
    final titleColor = isDark ? AppColors.warmIvory : AppColors.inkBlack;
    final secondaryColor = isDark
        ? AppColors.textSecondary
        : AppColors.stoneGrey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow,
          style: typo.overline.copyWith(color: secondaryColor),
        ),
        SizedBox(height: tokens.gapXs),
        Text(
          title,
          style: typo.displayHero.copyWith(
            fontSize: tokens.heroFontSize,
            color: titleColor,
          ),
        ),
        SizedBox(height: tokens.gapSm),
        Text(
          subtitle,
          style: typo.body.copyWith(color: secondaryColor),
        ),
      ],
    );
  }
}
