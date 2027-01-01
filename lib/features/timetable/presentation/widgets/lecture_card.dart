import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class LectureCard extends StatelessWidget {
  final LectureEntity lecture;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LectureCard({
    super.key,
    required this.lecture,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatMinutes(int totalMinutes) {
    final hour = totalMinutes ~/ 60;
    final minute = totalMinutes % 60;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;
    final room = lecture.room.trim();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(tokens.gapMd),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        border: Border.all(
          color: AppColors.cardBorderLight,
          width: AppSpacing.borderThin,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lecture.subjectName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typo.displayHero.copyWith(
                        fontSize: 24,
                        color: AppColors.inkBlack,
                      ),
                    ),
                    if (room.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.microXs),
                      Text(
                        room,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typo.caption.copyWith(
                          color: AppColors.pebbleGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.microMd),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lecture.type.label,
                  style: typo.caption.copyWith(
                    color: AppColors.stoneGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.gapMd),

          Row(
            children: [
              Expanded(
                child: _TimeColumn(
                  label: 'FROM',
                  value: _formatMinutes(lecture.startMinutes),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.stoneGrey,
                ),
              ),
              Expanded(
                child: _TimeColumn(
                  label: 'TO',
                  value: _formatMinutes(lecture.endMinutes),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.gapMd),

          const Divider(
            height: 1,
            thickness: AppSpacing.borderThin,
            color: AppColors.hairlineBorder,
          ),
          SizedBox(height: tokens.gapSm),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CardAction(
                icon: Icons.edit_outlined,
                label: 'Edit class',
                color: AppColors.inkBlack,
                fontWeight: FontWeight.w500,
                onTap: onEdit,
              ),
              _CardAction(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                color: AppColors.stoneGrey,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final String label;
  final String value;

  const _TimeColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: typo.overline.copyWith(
            fontSize: 10,
            color: AppColors.pebbleGrey,
          ),
        ),
        const SizedBox(height: AppSpacing.microXs),
        Text(
          value,
          style: typo.bodyMedium.copyWith(
            fontSize: 16,
            color: AppColors.inkBlack,
          ),
        ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final FontWeight fontWeight;
  final VoidCallback onTap;

  const _CardAction({
    required this.icon,
    required this.label,
    required this.color,
    this.fontWeight = FontWeight.w400,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: AppSpacing.microSm),
          Text(
            label,
            style: context.typo.bodyMuted.copyWith(
              color: color,
              fontWeight: fontWeight,
            ),
          ),
        ],
      ),
    );
  }
}
