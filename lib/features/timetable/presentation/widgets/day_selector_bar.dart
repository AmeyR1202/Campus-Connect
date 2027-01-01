import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';

class DaySelectorBar extends StatelessWidget {
  final DayOfWeek selectedDay;
  final ValueChanged<DayOfWeek> onDaySelected;
  const DaySelectorBar({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return Row(
      children: DayOfWeek.values.map((day) {
        final isSelected = day == selectedDay;
        return Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onDaySelected(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(vertical: tokens.gapXs),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.inkBlack : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    day.shortLabel,
                    style: typo.bodyMuted.copyWith(
                      color: isSelected
                          ? AppColors.pureWhite
                          : AppColors.stoneGrey,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),

                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.pureWhite
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
