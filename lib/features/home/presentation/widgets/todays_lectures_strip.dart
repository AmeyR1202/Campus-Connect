import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class TodaysLecturesStrip extends StatelessWidget {
  final int lectureCount;
  final VoidCallback? onTap;

  const TodaysLecturesStrip({
    super.key,
    required this.lectureCount,
    this.onTap,
  });

  String get _countLabel =>
      lectureCount == 1 ? '1 Lecture' : '$lectureCount Lectures';

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.calendar_today_outlined,
                size: AppSpacing.iconSm,
                color: AppColors.inkBlack,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Today's Lectures",
                style: typo.body.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.stoneGrey,
                ),
              ),
            ),
            Text(
              _countLabel,
              style: typo.label.copyWith(
                fontSize: 13.5,
                color: AppColors.inkBlack,
              ),
            ),
            const SizedBox(width: AppSpacing.microXs),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.stoneGrey,
            ),
          ],
        ),
      ),
    );
  }
}
