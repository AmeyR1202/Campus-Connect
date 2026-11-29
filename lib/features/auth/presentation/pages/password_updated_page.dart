import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_status_template.dart';
import 'package:flutter/material.dart';

@RoutePage()
class PasswordUpdatedPage extends StatelessWidget {
  final String email;

  const PasswordUpdatedPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return AuthStatusTemplate(
      isDark: false,
      showBackButton: true,
      onBackPressed: () => context.router.replaceAll([const LoginRoute()]),
      graphicCaption: 'ALL SET',
      eyebrow: 'PASSWORD UPDATED',
      title: 'A fresh start,\nall sorted.',
      subtitle:
          'Your password has been updated. Log in with your new password to join back on campus.',
      email: email,
      emailLeadingIcon: Icons.mail_outline_rounded,
      buttonText: 'Back to log in',
      onButtonPressed: () => context.router.replaceAll([const LoginRoute()]),
      footerCaption: 'Back to your people.',
    );
  }
}

