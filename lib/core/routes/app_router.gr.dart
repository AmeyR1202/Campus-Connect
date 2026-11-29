// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i13;
import 'package:campus_connect/features/auth/presentation/pages/account_ready_page.dart'
    as _i1;
import 'package:campus_connect/features/auth/presentation/pages/forgot_password_page.dart'
    as _i2;
import 'package:campus_connect/features/auth/presentation/pages/login_page.dart'
    as _i4;
import 'package:campus_connect/features/auth/presentation/pages/onboarding_community_page.dart'
    as _i5;
import 'package:campus_connect/features/auth/presentation/pages/onboarding_page.dart'
    as _i6;
import 'package:campus_connect/features/auth/presentation/pages/onboarding_schedule_page.dart'
    as _i7;
import 'package:campus_connect/features/auth/presentation/pages/password_updated_page.dart'
    as _i8;
import 'package:campus_connect/features/auth/presentation/pages/set_new_password_page.dart'
    as _i9;
import 'package:campus_connect/features/auth/presentation/pages/signup_page.dart'
    as _i10;
import 'package:campus_connect/features/auth/presentation/pages/verify_email_page.dart'
    as _i12;
import 'package:campus_connect/features/home/presentation/pages/home_page.dart'
    as _i3;
import 'package:campus_connect/features/splash/presentation/pages/splash_page.dart'
    as _i11;
import 'package:flutter/material.dart' as _i14;

/// generated route for
/// [_i1.AccountReadyPage]
class AccountReadyRoute extends _i13.PageRouteInfo<void> {
  const AccountReadyRoute({List<_i13.PageRouteInfo>? children})
    : super(AccountReadyRoute.name, initialChildren: children);

  static const String name = 'AccountReadyRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i1.AccountReadyPage();
    },
  );
}

/// generated route for
/// [_i2.ForgotPasswordPage]
class ForgotPasswordRoute extends _i13.PageRouteInfo<void> {
  const ForgotPasswordRoute({List<_i13.PageRouteInfo>? children})
    : super(ForgotPasswordRoute.name, initialChildren: children);

  static const String name = 'ForgotPasswordRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i2.ForgotPasswordPage();
    },
  );
}

/// generated route for
/// [_i3.HomePage]
class HomeRoute extends _i13.PageRouteInfo<void> {
  const HomeRoute({List<_i13.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i3.HomePage();
    },
  );
}

/// generated route for
/// [_i4.LoginPage]
class LoginRoute extends _i13.PageRouteInfo<void> {
  const LoginRoute({List<_i13.PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i4.LoginPage();
    },
  );
}

/// generated route for
/// [_i5.OnboardingCommunityPage]
class OnboardingCommunityRoute extends _i13.PageRouteInfo<void> {
  const OnboardingCommunityRoute({List<_i13.PageRouteInfo>? children})
    : super(OnboardingCommunityRoute.name, initialChildren: children);

  static const String name = 'OnboardingCommunityRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i5.OnboardingCommunityPage();
    },
  );
}

/// generated route for
/// [_i6.OnboardingPage]
class OnboardingRoute extends _i13.PageRouteInfo<void> {
  const OnboardingRoute({List<_i13.PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i6.OnboardingPage();
    },
  );
}

/// generated route for
/// [_i7.OnboardingSchedulePage]
class OnboardingScheduleRoute extends _i13.PageRouteInfo<void> {
  const OnboardingScheduleRoute({List<_i13.PageRouteInfo>? children})
    : super(OnboardingScheduleRoute.name, initialChildren: children);

  static const String name = 'OnboardingScheduleRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i7.OnboardingSchedulePage();
    },
  );
}

/// generated route for
/// [_i8.PasswordUpdatedPage]
class PasswordUpdatedRoute
    extends _i13.PageRouteInfo<PasswordUpdatedRouteArgs> {
  PasswordUpdatedRoute({
    _i14.Key? key,
    required String email,
    List<_i13.PageRouteInfo>? children,
  }) : super(
         PasswordUpdatedRoute.name,
         args: PasswordUpdatedRouteArgs(key: key, email: email),
         initialChildren: children,
       );

  static const String name = 'PasswordUpdatedRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PasswordUpdatedRouteArgs>();
      return _i8.PasswordUpdatedPage(key: args.key, email: args.email);
    },
  );
}

class PasswordUpdatedRouteArgs {
  const PasswordUpdatedRouteArgs({this.key, required this.email});

  final _i14.Key? key;

  final String email;

  @override
  String toString() {
    return 'PasswordUpdatedRouteArgs{key: $key, email: $email}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PasswordUpdatedRouteArgs) return false;
    return key == other.key && email == other.email;
  }

  @override
  int get hashCode => key.hashCode ^ email.hashCode;
}

/// generated route for
/// [_i9.SetNewPasswordPage]
class SetNewPasswordRoute extends _i13.PageRouteInfo<SetNewPasswordRouteArgs> {
  SetNewPasswordRoute({
    _i14.Key? key,
    required String oobCode,
    required String email,
    List<_i13.PageRouteInfo>? children,
  }) : super(
         SetNewPasswordRoute.name,
         args: SetNewPasswordRouteArgs(
           key: key,
           oobCode: oobCode,
           email: email,
         ),
         initialChildren: children,
       );

  static const String name = 'SetNewPasswordRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SetNewPasswordRouteArgs>();
      return _i9.SetNewPasswordPage(
        key: args.key,
        oobCode: args.oobCode,
        email: args.email,
      );
    },
  );
}

class SetNewPasswordRouteArgs {
  const SetNewPasswordRouteArgs({
    this.key,
    required this.oobCode,
    required this.email,
  });

  final _i14.Key? key;

  final String oobCode;

  final String email;

  @override
  String toString() {
    return 'SetNewPasswordRouteArgs{key: $key, oobCode: $oobCode, email: $email}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SetNewPasswordRouteArgs) return false;
    return key == other.key && oobCode == other.oobCode && email == other.email;
  }

  @override
  int get hashCode => key.hashCode ^ oobCode.hashCode ^ email.hashCode;
}

/// generated route for
/// [_i10.SignUpPage]
class SignUpRoute extends _i13.PageRouteInfo<void> {
  const SignUpRoute({List<_i13.PageRouteInfo>? children})
    : super(SignUpRoute.name, initialChildren: children);

  static const String name = 'SignUpRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i10.SignUpPage();
    },
  );
}

/// generated route for
/// [_i11.SplashPage]
class SplashRoute extends _i13.PageRouteInfo<void> {
  const SplashRoute({List<_i13.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i11.SplashPage();
    },
  );
}

/// generated route for
/// [_i12.VerifyEmailPage]
class VerifyEmailRoute extends _i13.PageRouteInfo<void> {
  const VerifyEmailRoute({List<_i13.PageRouteInfo>? children})
    : super(VerifyEmailRoute.name, initialChildren: children);

  static const String name = 'VerifyEmailRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i12.VerifyEmailPage();
    },
  );
}
