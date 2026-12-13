import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/widgets/social_sign_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shared Google + Apple social sign-in section and hairline email divider
/// used by both [LoginPage] and [SignUpPage].
class SocialAuthSection extends StatelessWidget {
  final String dividerText;
  final bool isLoading;

  const SocialAuthSection({
    super.key,
    required this.dividerText,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SocialSignInButton(
          title: 'Sign in with Google',
          icon: SvgPicture.asset(
            'assets/svgs/google.svg',
            width: 20,
            height: 20,
          ),
          onPressed: isLoading
              ? null
              : () => context.read<AuthBloc>().add(
                  const GoogleSignInSubmitted(),
                ),
        ),
        SizedBox(height: tokens.gapSm),
        SocialSignInButton(
          title: 'Sign in with Apple',
          icon: SvgPicture.asset(
            'assets/svgs/apple-mono.svg',
            width: 20,
            height: 20,
          ),
          onPressed: isLoading
              ? null
              : () => context.read<AuthBloc>().add(
                  const AppleSignInSubmitted(),
                ),
        ),
        SizedBox(height: tokens.gapMd),
        Row(
          children: [
            const Expanded(
              child: Divider(
                color: AppColors.hairlineBorder,
                thickness: AppSpacing.borderThin,
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  dividerText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.caption.copyWith(
                    color: AppColors.pebbleGrey,
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Divider(
                color: AppColors.hairlineBorder,
                thickness: AppSpacing.borderThin,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
