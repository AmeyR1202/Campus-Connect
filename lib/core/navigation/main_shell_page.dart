import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/di/injection.dart';
import 'package:campus_connect/core/navigation/app_bottom_nav_bar.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.whenOrNull(
      authenticated: (user) => user.userId,
      emailVerified: (user) => user?.userId,
    );
    return BlocProvider<TimetableBloc>(
      create: (_) {
        final bloc = sl<TimetableBloc>();

        if (userId != null) {
          bloc.add(TimetableEvent.started(userId));
        }

        return bloc;
      },
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (_, current) =>
            current.maybeWhen(unauthenticated: () => true, orElse: () => false),

        listener: (context, state) {
          context.router.replaceAll([const LoginRoute()]);
        },

        // 4. Main authenticated application shell
        child: AutoTabsScaffold(
          routes: const [
            HomeRoute(),
            AttendanceRoute(),
            ManageTimetableRoute(),
            ProfileRoute(),
          ],

          // 5. Connect bottom navigation
          bottomNavigationBuilder: (_, tabsRouter) {
            return AppBottomNavBar(
              currentIndex: tabsRouter.activeIndex,
              onTap: tabsRouter.setActiveIndex,
            );
          },
        ),
      ),
    );
  }
}
