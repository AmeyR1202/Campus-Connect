import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Declarative route guard protecting authenticated screens.
///
/// Reads the single source of truth [AuthBloc] from the root navigator context:
/// - Authenticated & verified -> allows navigation
/// - Unverified               -> redirects to [VerifyEmailRoute]
/// - Otherwise                -> redirects to [LoginRoute]
class AuthGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final navContext = router.navigatorKey.currentContext;
    if (navContext == null) {
      resolver.redirectUntil(const LoginRoute());
      return;
    }

    final authState = navContext.read<AuthBloc>().state;
    authState.maybeWhen(
      authenticated: (_) => resolver.next(true),
      emailVerified: (user) => user != null
          ? resolver.next(true)
          : resolver.redirectUntil(const LoginRoute()),
      unverified: (_) => resolver.redirectUntil(const VerifyEmailRoute()),
      orElse: () => resolver.redirectUntil(const LoginRoute()),
    );
  }
}
