import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (label: 'Home', asset: 'assets/svgs/house_bottom.svg'),
    (label: 'Attendance', asset: 'assets/svgs/attendance_bottom_svg.svg'),
    (label: 'Timetable', asset: 'assets/svgs/timetable_bottom_svg.svg'),
    (label: 'Profile', asset: 'assets/svgs/profile_bottom_svg.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        border: Border(
          top: BorderSide(color: AppColors.hairlineBorder, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.microMd),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.inkBlack
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: SvgPicture.asset(
                          item.asset,
                          width: AppSpacing.iconSm,
                          height: AppSpacing.iconSm,
                          colorFilter: ColorFilter.mode(
                            isSelected
                                ? AppColors.pureWhite
                                : AppColors.stoneGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),

                      SizedBox(height: AppSpacing.microXs),

                      Text(
                        item.label,
                        style: typo.caption.copyWith(
                          color: isSelected
                              ? AppColors.inkBlack
                              : AppColors.stoneGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
