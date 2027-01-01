import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class CampusFeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const CampusFeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
}

class CampusFeaturesGrid extends StatelessWidget {
  final List<CampusFeatureItem> items;

  const CampusFeaturesGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Campus Features',
              style: typo.displayHero.copyWith(
                fontSize: 26,
                color: AppColors.inkBlack,
              ),
            ),
            Text(
              'EXPLORE',
              style: typo.overline.copyWith(color: AppColors.pebbleGrey),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var rowStart = 0; rowStart < items.length; rowStart += 2)
          Row(
            children: [
              Expanded(
                child: _FeatureGridCell(
                  item: items[rowStart],
                  showRightBorder: true,
                  showBottomBorder: rowStart + 2 < items.length,
                ),
              ),
              Expanded(
                child: rowStart + 1 < items.length
                    ? _FeatureGridCell(
                        item: items[rowStart + 1],
                        showRightBorder: false,
                        showBottomBorder: rowStart + 2 < items.length,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}

class _FeatureGridCell extends StatelessWidget {
  final CampusFeatureItem item;
  final bool showRightBorder;
  final bool showBottomBorder;

  const _FeatureGridCell({
    required this.item,
    required this.showRightBorder,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;
    const hairline = BorderSide(
      color: AppColors.hairlineBorder,
      width: AppSpacing.borderThin,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          right: showRightBorder ? hairline : BorderSide.none,
          bottom: showBottomBorder ? hairline : BorderSide.none,
        ),
      ),
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(item.icon, size: 20, color: AppColors.inkBlack),
                  const Icon(
                    Icons.north_east_rounded,
                    size: 14,
                    color: AppColors.inkBlack,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typo.label.copyWith(
                  fontSize: 14.5,
                  color: AppColors.inkBlack,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typo.caption.copyWith(color: AppColors.pebbleGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
