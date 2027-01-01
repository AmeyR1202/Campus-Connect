import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/home/presentation/widgets/attendance_summary_card.dart';
import 'package:campus_connect/features/home/presentation/widgets/bunk_planning_card.dart';
import 'package:campus_connect/features/home/presentation/widgets/campus_features_grid.dart';
import 'package:campus_connect/features/home/presentation/widgets/home_header_widget.dart';
import 'package:campus_connect/features/home/presentation/widgets/todays_lectures_strip.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  String _resolveFirstName(AuthState state) {
    final fullName = state.whenOrNull(
      authenticated: (user) => user.username,
      emailVerified: (user) => user?.username,
    );
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return 'Student';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  void _switchTab(BuildContext context, int index) {
    AutoTabsRouter.of(context).setActiveIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          ModalRoute.of(context)?.isCurrent ?? false,
      listener: (context, state) {
        state.whenOrNull(
          unauthenticated: () {
            context.router.replaceAll([const LoginRoute()]);
          },
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.horizontalPadding,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return HomeHeaderWidget(
                      userName: _resolveFirstName(state),
                      onAvatarTap: () => _switchTab(context, 3),
                    );
                  },
                ),
                SizedBox(height: tokens.gapMd),
                AttendanceSummaryCard(
                  percentage: 100.0,
                  safeToBunkCount: 1,
                  inDangerCount: 1,
                  onTap: () => _switchTab(context, 1),
                  onSafeToBunkTap: () => _switchTab(context, 1),
                  onInDangerTap: () => _switchTab(context, 1),
                ),
                SizedBox(height: tokens.gapSm),
                BlocSelector<TimetableBloc, TimetableState, int>(
                  selector: (state) {
                    final today = DayOfWeek.fromDateTime((DateTime.now()));
                    return state.lectures.where((l) => l.day == today).length;
                  },
                  builder: (context, todayCount) => TodaysLecturesStrip(
                    lectureCount: todayCount,
                    onTap: () => _switchTab(context, 2),
                  ),
                ),
                SizedBox(height: tokens.gapSm),
                BunkPlanningCard(
                  classesToAttend: 0,
                  summaryText:
                      'You have 3 bunks elsewhere, but fix your 1 danger subjects first.',
                  subjects: const [
                    BunkSubjectItem(name: 'OS', count: 0, isDanger: true),
                    BunkSubjectItem(name: 'DBMS', count: 3, isDanger: false),
                  ],
                  onFilterTap: () => _switchTab(context, 1),
                ),
                SizedBox(height: tokens.gapLg),
                CampusFeaturesGrid(
                  items: [
                    const CampusFeatureItem(
                      icon: Icons.search_rounded,
                      title: 'Lost & Found',
                      subtitle: '2 new items',
                    ),
                    CampusFeatureItem(
                      icon: Icons.calendar_today_outlined,
                      title: 'Timetable',
                      subtitle: 'My schedule',
                      onTap: () => _switchTab(context, 2),
                    ),
                    const CampusFeatureItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Discussions',
                      subtitle: '5 active threads',
                    ),
                    const CampusFeatureItem(
                      icon: Icons.article_outlined,
                      title: 'Blogs',
                      subtitle: 'Latest posts',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
