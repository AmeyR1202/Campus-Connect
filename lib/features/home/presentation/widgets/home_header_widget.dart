import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class HomeHeaderWidget extends StatelessWidget {
  final String userName;
  final VoidCallback? onAvatarTap;

  const HomeHeaderWidget({
    super.key,
    required this.userName,
    this.onAvatarTap,
  });

  String get _initial {
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR CAMPUS, CONNECTED',
                style: typo.overline.copyWith(color: AppColors.stoneGrey),
              ),
              const SizedBox(height: AppSpacing.microXs),
              Text(
                'Hey, $userName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typo.displayHero.copyWith(
                  fontSize: 38,
                  color: AppColors.inkBlack,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.microMd),
        GestureDetector(
          onTap: onAvatarTap,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.pureWhite,
              border: Border.all(
                color: AppColors.hairlineBorder,
                width: AppSpacing.borderThin,
              ),
            ),
            child: Text(
              _initial,
              style: typo.displayHero.copyWith(
                fontSize: 20,
                color: AppColors.inkBlack,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
