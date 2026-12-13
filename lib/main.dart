import 'package:campus_connect/core/di/injection.dart';
import 'package:campus_connect/core/responsive/app_responsive_tokens.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/routes/app_router.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/services/auth_deep_link_service.dart';
import 'package:campus_connect/core/theme/app_theme.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // firebase initialize
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Initialize Dependency Injection (GetIt)
  await initDependencies();
  runApp(const CampusConnect());
}

class CampusConnect extends StatefulWidget {
  const CampusConnect({super.key});

  @override
  State<CampusConnect> createState() => _CampusConnectState();
}

class _CampusConnectState extends State<CampusConnect> {
  static const _routesHandlingOwnFailures = {
    LoginRoute.name,
    SignUpRoute.name,
    VerifyEmailRoute.name,
    ForgotPasswordRoute.name,
    SetNewPasswordRoute.name,
  };

  late final AuthBloc _authBloc;
  late final AuthDeepLinkService _deepLinkService;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = sl<AppRouter>();
    _authBloc = sl<AuthBloc>()..add(const AuthEvent.authCheckRequested());
    _deepLinkService = AuthDeepLinkService()..init(_authBloc.add);
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: MaterialApp.router(
        title: 'Campus Connect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _appRouter.config(),
        builder: (context, child) {
          // Use sizeOf + paddingOf instead of MediaQuery.of(context) so
          // keyboard viewInsets animations never trigger root token rebuilds.
          final size = MediaQuery.sizeOf(context);
          final padding = MediaQuery.paddingOf(context);
          final safeViewport = Size(
            (size.width - padding.horizontal).clamp(0.0, double.infinity),
            (size.height - padding.vertical).clamp(0.0, double.infinity),
          );
          final tokens = AppResponsiveTokens.resolve(safeViewport);

          return MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.85,
            maxScaleFactor: 1.25,
            child: ResponsiveScope(
              tokens: tokens,
              child: BlocListener<AuthBloc, AuthState>(
                listener: (context, state) {
                  state.whenOrNull(
                    emailVerified: (_) {
                      if (_appRouter.current.name != AccountReadyRoute.name) {
                        _appRouter.replaceAll([const AccountReadyRoute()]);
                      }
                    },
                    passwordResetCodeVerified: (oobCode, email) {
                      _appRouter.replaceAll([
                        const LoginRoute(),
                        SetNewPasswordRoute(oobCode: oobCode, email: email),
                      ]);
                    },
                    failure: (failure) {
                      if (!_routesHandlingOwnFailures.contains(
                        _appRouter.current.name,
                      )) {
                        ScaffoldMessenger.maybeOf(context)
                          ?..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(failure.message)),
                          );
                      }
                    },
                  );
                },
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }
}
