import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_status_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class AccountReadyPage extends StatelessWidget {
  const AccountReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context
        .select<AuthBloc, ({String name, String email, bool signedIn})>(
          (bloc) => bloc.state.maybeWhen(
            authenticated: (u) =>
                (name: u.username, email: u.email, signedIn: true),
            emailVerified: (u) => (
              name: u?.username ?? '',
              email: u?.email ?? '',
              signedIn: u != null,
            ),
            orElse: () => (name: '', email: '', signedIn: false),
          ),
        );

    final firstName = user.name.trim().split(' ').first;
    final headline = firstName.isNotEmpty
        ? 'You belong\nhere, $firstName.'
        : 'You belong\nhere.';

    return AuthStatusTemplate(
      isDark: true,
      showBackButton: false,
      graphicCaption: "YOU'RE VERIFIED",
      eyebrow: 'EMAIL VERIFIED',
      title: headline,
      subtitle:
          'Your email is verified, and your account is ready. Welcome to your campus community.',
      email: user.email,
      emailLeadingIcon: Icons.mail_outline_rounded,
      buttonText: user.signedIn ? 'Enter Campus Connect' : 'Continue to log in',
      onButtonPressed: () {
        context.router.replaceAll([
          user.signedIn ? const MainShellRoute() : const LoginRoute(),
        ]);
      },
      footerCaption: 'WELCOME TO YOUR CAMPUS, YOUR CONVERSATION',
    );
  }
}
