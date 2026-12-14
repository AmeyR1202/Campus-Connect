import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class _OnboardingCardFrame extends StatelessWidget {
  static const double _cardRadius = 16.0;
  static const double _cardAspectRatio = 346 / 292; // Native Figma asset ratio

  final String leftCaption;
  final String rightCaption;
  final Widget child;

  const _OnboardingCardFrame({
    required this.leftCaption,
    required this.rightCaption,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final captionStyle = context.typo.overline.copyWith(
      fontSize: 10,
      letterSpacing: 1.2,
      color: AppColors.textMuted,
    );

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(_cardRadius),
          child: AspectRatio(aspectRatio: _cardAspectRatio, child: child),
        ),
        const SizedBox(height: AppSpacing.microMd),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                leftCaption,
                overflow: TextOverflow.ellipsis,
                style: captionStyle,
              ),
            ),
            const SizedBox(width: AppSpacing.microMd),
            Text(rightCaption, style: captionStyle),
          ],
        ),
      ],
    );
  }
}

class Slide1CampusCard extends StatelessWidget {
  const Slide1CampusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingCardFrame(
      leftCaption: 'A PLACE TO BELONG',
      rightCaption: 'C / C',
      child: Image.asset('assets/images/campus_image.png', fit: BoxFit.cover),
    );
  }
}

// Slide 2 Card: "Your Monday" Schedule

class Slide2ScheduleCard extends StatelessWidget {
  const Slide2ScheduleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return _OnboardingCardFrame(
      leftCaption: 'ONE SCHEDULE FOR EVERYTHING',
      rightCaption: 'LIVE SYNC',
      child: Container(
        padding: EdgeInsets.all(tokens.gapSm),
        decoration: BoxDecoration(
          color: AppColors.ivorySurface,
          borderRadius: BorderRadius.circular(_OnboardingCardFrame._cardRadius),
          border: Border.all(
            color: AppColors.hairlineBorder,
            width: AppSpacing.borderThin,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Header: "Your Monday" + Day selector pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Your Monday',
                      style: typo.headlineItalic.copyWith(
                        color: AppColors.pureBlack,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.microMd),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDayPill(context, 'M', isActive: true),
                    const SizedBox(width: AppSpacing.microXs),
                    _buildDayPill(context, 'T'),
                    const SizedBox(width: AppSpacing.microXs),
                    _buildDayPill(context, 'W'),
                    const SizedBox(width: AppSpacing.microXs),
                    _buildDayPill(context, 'T'),
                    const SizedBox(width: AppSpacing.microXs),
                    _buildDayPill(context, 'F'),
                  ],
                ),
              ],
            ),

            // Schedule item 1: Design Thinking
            _ScheduleTile(
              horizontalPadding: tokens.gapSm,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Design Thinking',
                          overflow: TextOverflow.ellipsis,
                          style: typo.label.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.pureBlack,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Hall B402 • Main Building',
                          overflow: TextOverflow.ellipsis,
                          style: typo.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.microMd),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.microMd,
                      vertical: AppSpacing.microXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.avatarSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.microSm),
                    ),
                    child: Text(
                      '10:00 - 11:30',
                      style: typo.overline.copyWith(
                        fontSize: 10,
                        letterSpacing: 0,
                        color: AppColors.pureBlack,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Schedule item 2: Attendance / Status notice
            _ScheduleTile(
              horizontalPadding: tokens.gapSm,
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.emeraldGreen,
                  ),
                  const SizedBox(width: AppSpacing.microMd),
                  Expanded(
                    child: Text(
                      'Attendance is high • 10/12 sessions',
                      overflow: TextOverflow.ellipsis,
                      style: typo.caption.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.pureBlack,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 10,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDayPill(
    BuildContext context,
    String day, {
    bool isActive = false,
  }) {
    return Container(
      width: 22,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? AppColors.pureBlack : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.microSm),
        border: isActive
            ? null
            : Border.all(
                color: AppColors.outlineGrey,
                width: AppSpacing.borderThin,
              ),
      ),
      child: Text(
        day,
        style: context.typo.overline.copyWith(
          fontSize: 10,
          letterSpacing: 0,
          color: isActive ? AppColors.pureWhite : AppColors.neutralGrey,
        ),
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  final double horizontalPadding;
  final Widget child;

  const _ScheduleTile({required this.horizontalPadding, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.microMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.cardBorderLight,
          width: AppSpacing.borderThin,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Slide 3 Card: Student Communities

class Slide3CommunityCard extends StatelessWidget {
  const Slide3CommunityCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return _OnboardingCardFrame(
      leftCaption: 'A SPACE FOR EVERYONE',
      rightCaption: '120+ COMMUNITIES',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.inkBlack,
          borderRadius: BorderRadius.circular(_OnboardingCardFrame._cardRadius),
        ),
        child: Column(
          children: [
            // Upper photo: Student group photography from Figma
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Image.asset(
                  'assets/images/students_image.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Lower banner: Attached event pill (#151515) matching Figma SVG
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.gapSm,
                  vertical: AppSpacing.microMd,
                ),
                color: AppColors.inkBlack,
                child: Row(
                  children: [
                    // Calendar Icon
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.microSm),
                      ),
                      child: const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: AppColors.offWhite,
                      ),
                    ),
                    SizedBox(width: tokens.gapSm),

                    // Event title & schedule
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'CATCH ME ON THE GRASS',
                            overflow: TextOverflow.ellipsis,
                            style: typo.overline.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: AppColors.offWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'FRI • 23 OCT • 5:00 PM',
                            overflow: TextOverflow.ellipsis,
                            style: typo.caption.copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                              color: AppColors.silverGrey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action arrow
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: AppSpacing.iconSm,
                      color: AppColors.offWhite,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
