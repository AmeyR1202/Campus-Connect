import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class AttendanceSummaryCard extends StatelessWidget {
  final double percentage;
  final int safeToBunkCount;
  final int inDangerCount;
  final double targetPercentage;
  final VoidCallback? onTap;
  final VoidCallback? onSafeToBunkTap;
  final VoidCallback? onInDangerTap;

  const AttendanceSummaryCard({
    super.key,
    required this.percentage,
    required this.safeToBunkCount,
    required this.inDangerCount,
    this.targetPercentage = 75.0,
    this.onTap,
    this.onSafeToBunkTap,
    this.onInDangerTap,
  });

  Color get _statusColor {
    if (percentage >= targetPercentage) return AppColors.attendanceSafe;
    if (percentage >= targetPercentage - 10) {
      return AppColors.attendanceModerate;
    }
    return AppColors.attendanceDanger;
  }

  String _subjectLabel(int count) =>
      count == 1 ? '$count Subject' : '$count Subjects';

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;
    final statusColor = _statusColor;
    final clampedProgress = (percentage / 100).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: AppColors.hairlineBorder,
          width: AppSpacing.borderThin,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Attendance summary',
                      style: typo.bodyMuted.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.stoneGrey,
                      ),
                    ),
                    const Icon(
                      Icons.north_east_rounded,
                      size: 16,
                      color: AppColors.inkBlack,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          percentage.toStringAsFixed(1),
                          style: typo.displayHero.copyWith(
                            fontSize: 48,
                            letterSpacing: -1.0,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '%',
                          style: typo.displayHero.copyWith(
                            fontSize: 24,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 24,
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    value: clampedProgress,
                    backgroundColor: AppColors.softSurface,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _FooterStatTile(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Safe to Bunk',
                        value: _subjectLabel(safeToBunkCount),
                        onTap: onSafeToBunkTap,
                      ),
                    ),
                    const SizedBox(
                      height: 32,
                      child: VerticalDivider(
                        width: 24,
                        thickness: AppSpacing.borderThin,
                        color: AppColors.hairlineBorder,
                      ),
                    ),
                    Expanded(
                      child: _FooterStatTile(
                        icon: Icons.error_outline_rounded,
                        label: 'In Danger',
                        value: _subjectLabel(inDangerCount),
                        onTap: onInDangerTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterStatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _FooterStatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.inkBlack),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: typo.caption.copyWith(
                    fontSize: 11.5,
                    color: AppColors.pebbleGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: typo.label.copyWith(
                    fontSize: 13.5,
                    color: AppColors.inkBlack,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: AppColors.pebbleGrey,
          ),
        ],
      ),
    );
  }
}
