import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/core/utils/app_snackbar.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_state.dart';
import 'package:campus_connect/features/timetable/presentation/widgets/day_selector_bar.dart';
import 'package:campus_connect/features/timetable/presentation/widgets/lecture_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:campus_connect/features/timetable/presentation/widgets/lecture_form_sheet.dart';

@RoutePage()
class ManageTimetablePage extends StatelessWidget {
  const ManageTimetablePage({super.key});

  void _handleBack(BuildContext context) {
    if (context.router.canPop()) {
      context.router.maybePop();
      return;
    }
    AutoTabsRouter.of(context).setActiveIndex(0);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.select(
      (AuthBloc bloc) => bloc.state.whenOrNull(
        authenticated: (u) => u.userId,
        emailVerified: (u) => u?.userId,
      ),
    );
    final tokens = context.tokens;
    final typo = context.typo;

    return BlocListener<TimetableBloc, TimetableState>(
      listenWhen: (previous, current) =>
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          current.failure != null &&
          previous.failure != current.failure,
      listener: (context, state) {
        final failure = state.failure;
        if (failure != null) {
          context.showErrorSnackBar(failure.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: tokens.formMaxWidth),
              child: BlocBuilder<TimetableBloc, TimetableState>(
                builder: (context, state) {
                  final dayLectures = state.lecturesForSelectedDay;
                  final classCountLabel = dayLectures.length == 1
                      ? '1 class'
                      : '${dayLectures.length} classes';

                  return RefreshIndicator(
                    color: AppColors.inkBlack,
                    backgroundColor: AppColors.pureWhite,
                    onRefresh: () async {
                      if (userId == null) return;
                      final bloc = context.read<TimetableBloc>();
                      bloc.add(TimetableEvent.syncRequested(userId));
                      await bloc.stream
                          .firstWhere((s) => !s.isSyncing)
                          .timeout(
                            const Duration(seconds: 15),
                            onTimeout: () => bloc.state,
                          );
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            tokens.horizontalPadding,
                            tokens.gapMd,
                            tokens.horizontalPadding,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _handleBack(context),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: AppColors.pureWhite,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.hairlineBorder,
                                                width: AppSpacing.borderThin,
                                              ),
                                            ),
                                            child: SvgPicture.asset(
                                              'assets/svgs/back_button.svg',
                                              width: AppSpacing.iconSm,
                                              height: AppSpacing.iconSm,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: AppSpacing.microMd,
                                          ),
                                          Text(
                                            'Back',
                                            style: typo.body.copyWith(
                                              color: AppColors.stoneGrey,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'MY CAMPUS',
                                      style: typo.overline.copyWith(
                                        color: AppColors.pebbleGrey,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: tokens.gapMd),

                                Text(
                                  'Manage Timetable',
                                  style: typo.displayHero.copyWith(
                                    fontSize: tokens.heroFontSize,
                                    color: AppColors.inkBlack,
                                  ),
                                ),
                                SizedBox(height: tokens.gapXs),
                                Text(
                                  'Your week, thoughtfully organised.',
                                  style: typo.bodyMuted.copyWith(
                                    color: AppColors.stoneGrey,
                                  ),
                                ),

                                SizedBox(height: tokens.gapMd),

                                DaySelectorBar(
                                  selectedDay: state.selectedDay,
                                  onDaySelected: (day) {
                                    context.read<TimetableBloc>().add(
                                      TimetableEvent.daySelected(day),
                                    );
                                  },
                                ),
                                SizedBox(height: tokens.gapMd),

                                AppButton(
                                  text: '+  Add class',
                                  variant: AppButtonVariant.dark,
                                  onPressed: () {
                                    if (userId != null) {
                                      LectureFormSheet.show(
                                        context,
                                        userId: userId,
                                        initialDay: state.selectedDay,
                                      );
                                    }
                                  },
                                ),
                                SizedBox(height: tokens.gapSm),
                                Center(
                                  child: Text(
                                    'Build your ${state.selectedDay.fullLabel}, one class at a time.',
                                    style: typo.caption.copyWith(
                                      color: AppColors.pebbleGrey,
                                    ),
                                  ),
                                ),
                                SizedBox(height: tokens.gapMd),

                                Center(
                                  child: Container(
                                    width: 88,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: AppColors.inkBlack,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                SizedBox(height: tokens.gapMd),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      state.selectedDay.fullLabel,
                                      style: typo.displayHero.copyWith(
                                        fontSize: 26,
                                        color: AppColors.inkBlack,
                                      ),
                                    ),
                                    Text(
                                      classCountLabel,
                                      style: typo.bodyMuted.copyWith(
                                        color: AppColors.pebbleGrey,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: tokens.gapMd),
                              ],
                            ),
                          ),
                        ),

                        if (state.isLoading && state.lectures.isEmpty)
                          SliverPadding(
                            padding: EdgeInsets.symmetric(
                              horizontal: tokens.horizontalPadding,
                              vertical: tokens.gapLg,
                            ),
                            sliver: const SliverToBoxAdapter(
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.inkBlack,
                                ),
                              ),
                            ),
                          )
                        else if (dayLectures.isEmpty)
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              tokens.horizontalPadding,
                              0,
                              tokens.horizontalPadding,
                              tokens.gapMd,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: _EmptyDayCard(
                                dayLabel: state.selectedDay.fullLabel,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              tokens.horizontalPadding,
                              0,
                              tokens.horizontalPadding,
                              tokens.gapMd,
                            ),
                            sliver: SliverList.separated(
                              itemCount: dayLectures.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: tokens.gapSm),
                              itemBuilder: (context, index) {
                                final lecture = dayLectures[index];
                                return LectureCard(
                                  lecture: lecture,
                                  onEdit: () {
                                    if (userId != null) {
                                      LectureFormSheet.show(
                                        context,
                                        userId: userId,
                                        initialDay: lecture.day,
                                        existingLecture: lecture,
                                      );
                                    }
                                  },
                                  onDelete: () {
                                    if (userId != null) {
                                      context.read<TimetableBloc>().add(
                                        TimetableEvent.lectureDeleted(
                                          userId: userId,
                                          lectureId: lecture.lectureId,
                                        ),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyDayCard extends StatelessWidget {
  final String dayLabel;

  const _EmptyDayCard({required this.dayLabel});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.gapMd,
        vertical: tokens.gapLg,
      ),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        border: Border.all(
          color: AppColors.cardBorderLight,
          width: AppSpacing.borderThin,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          Text(
            'No classes on $dayLabel',
            style: typo.bodyMedium.copyWith(color: AppColors.inkBlack),
          ),
          SizedBox(height: tokens.gapXs),
          Text(
            'Tap "+ Add class" above to schedule one.',
            style: typo.caption.copyWith(color: AppColors.pebbleGrey),
          ),
        ],
      ),
    );
  }
}
