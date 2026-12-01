import 'package:campus_connect/core/di/injection.dart';
import 'package:campus_connect/core/routes/app_router.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/services/auth_deep_link_service.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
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
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.pureWhite,
          useMaterial3: true,
        ),
        routerConfig: _appRouter.config(),
        builder: (context, child) {
          return BlocListener<AuthBloc, AuthState>(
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
                      ..showSnackBar(SnackBar(content: Text(failure.message)));
                  }
                },
              );
            },
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
