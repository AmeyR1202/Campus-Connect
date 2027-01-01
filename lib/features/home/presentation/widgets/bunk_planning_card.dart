import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class BunkSubjectItem {
  final String name;
  final int count;
  final bool isDanger;

  const BunkSubjectItem({
    required this.name,
    required this.count,
    required this.isDanger,
  });
}

class BunkPlanningCard extends StatelessWidget {
  final int classesToAttend;
  final String summaryText;
  final List<BunkSubjectItem> subjects;
  final VoidCallback? onFilterTap;

  const BunkPlanningCard({
    super.key,
    required this.classesToAttend,
    required this.summaryText,
    required this.subjects,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.inkBlack,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: AppColors.borderGrey,
          width: AppSpacing.borderThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bunk Planning',
                style: typo.bodyMuted.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.silverGrey,
                ),
              ),
              GestureDetector(
                onTap: onFilterTap,
                behavior: HitTestBehavior.opaque,
                child: const Icon(
                  Icons.tune_rounded,
                  size: AppSpacing.iconSm,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$classesToAttend',
                style: typo.displayHero.copyWith(
                  fontSize: 48,
                  color: AppColors.pureWhite,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'classes to attend',
                style: typo.body.copyWith(color: AppColors.silverGrey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            summaryText,
            style: typo.bodyMuted.copyWith(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          if (subjects.isNotEmpty) ...[
            const Divider(
              color: AppColors.borderGrey,
              height: 28,
              thickness: AppSpacing.borderThin,
            ),
            for (var i = 0; i < subjects.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _BunkSubjectRow(item: subjects[i]),
            ],
          ],
        ],
      ),
    );
  }
}

class _BunkSubjectRow extends StatelessWidget {
  final BunkSubjectItem item;

  const _BunkSubjectRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;
    final badgeLabel = item.isDanger
        ? 'Must Attend: ${item.count}'
        : 'Can Bunk: ${item.count}';

    return Row(
      children: [
        Icon(
          item.isDanger
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline_rounded,
          size: 16,
          color: item.isDanger ? AppColors.silverGrey : AppColors.textSecondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: typo.body.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.pureWhite,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: item.isDanger ? AppColors.pureWhite : AppColors.borderGrey,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badgeLabel,
            style: typo.caption.copyWith(
              fontSize: 11.5,
              fontWeight: item.isDanger ? FontWeight.w600 : FontWeight.w500,
              color: item.isDanger ? AppColors.inkBlack : AppColors.silverGrey,
            ),
          ),
        ),
      ],
    );
  }
}
