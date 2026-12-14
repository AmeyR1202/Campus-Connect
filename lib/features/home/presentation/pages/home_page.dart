import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;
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
        backgroundColor: AppColors.pureWhite,
        appBar: AppBar(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Campus Connect',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: AppColors.inkBlack,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppColors.inkBlack,
              ),
              onPressed: () {
                context.read<AuthBloc>().add(const LogoutSubmitted());
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: const SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.space_dashboard_outlined,
                    size: 40,
                    color: AppColors.pebbleGrey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Home',
                    style: TextStyle(
                      fontFamily: 'InstrumentSerif',
                      fontSize: 36,
                      height: 1.05,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your campus feed and schedule are coming soon.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppColors.stoneGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
