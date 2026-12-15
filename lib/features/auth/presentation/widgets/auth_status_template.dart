import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_scroll_shell.dart';
import 'package:campus_connect/features/auth/presentation/widgets/orbiting_mail_graphic.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared DRY template for celebration / completion screens with an orbiting
/// checkmark badge, email hairline row, primary CTA, and subtle footer
/// (used by both [AccountReadyPage] and [PasswordUpdatedPage]).
class AuthStatusTemplate extends StatelessWidget {
  final bool isDark;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final String graphicCaption;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String email;
  final IconData emailLeadingIcon;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final String footerCaption;

  const AuthStatusTemplate({
    super.key,
    this.isDark = false,
    this.showBackButton = true,
    this.onBackPressed,
    required this.graphicCaption,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.email,
    required this.emailLeadingIcon,
    required this.buttonText,
    required this.onButtonPressed,
    required this.footerCaption,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;
    final bgColor = isDark ? AppColors.pureBlack : AppColors.pureWhite;
    final secondaryColor = isDark
        ? AppColors.textSecondary
        : AppColors.stoneGrey;
    final emailColor = isDark ? AppColors.warmIvory : AppColors.inkBlack;
    final borderColor = isDark
        ? AppColors.borderGrey
        : AppColors.hairlineBorder;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgColor,
        body: AuthScrollShell(
          dismissKeyboardOnDrag: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeader(
                showBackButton: showBackButton,
                isDark: isDark,
                onBackPressed: onBackPressed,
              ),
              SizedBox(height: tokens.gapMd),

              // Orbiting Checkmark Badge
              Center(
                child: OrbitingMailGraphic(
                  icon: Icons.check_rounded,
                  isDark: isDark,
                ),
              ),
              SizedBox(height: tokens.gapSm),
              Center(
                child: Text(
                  graphicCaption,
                  style: typo.overline.copyWith(
                    fontSize: 10,
                    color: secondaryColor,
                  ),
                ),
              ),
              SizedBox(height: tokens.gapLg),

              // Hero Headline Block
              AuthHeroHeader(
                eyebrow: eyebrow,
                title: title,
                subtitle: subtitle,
                isDark: isDark,
              ),
              SizedBox(height: tokens.gapMd),

              // Email Hairline Row
              if (email.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: tokens.gapSm),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: borderColor,
                        width: AppSpacing.borderThin,
                      ),
                      bottom: BorderSide(
                        color: borderColor,
                        width: AppSpacing.borderThin,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        emailLeadingIcon,
                        size: AppSpacing.iconSm,
                        color: secondaryColor,
                      ),
                      SizedBox(width: tokens.gapSm),
                      Expanded(
                        child: Text(
                          email,
                          style: typo.body.copyWith(
                            fontWeight: FontWeight.w500,
                            color: emailColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(),
              SizedBox(height: tokens.gapMd),

              // Primary Action
              AppButton(
                text: buttonText,
                variant: isDark
                    ? AppButtonVariant.light
                    : AppButtonVariant.dark,
                trailing: const Icon(
                  Icons.arrow_forward,
                  size: AppSpacing.iconSm,
                ),
                onPressed: onButtonPressed,
              ),
              SizedBox(height: tokens.gapMd),

              // Subtle Footer Caption
              Center(
                child: Text(
                  footerCaption,
                  style: (isDark ? typo.overline : typo.headlineItalic)
                      .copyWith(
                        fontSize: isDark ? 10 : 18,
                        fontWeight: isDark ? FontWeight.w500 : FontWeight.w400,
                        letterSpacing: isDark ? 1.2 : 0.0,
                        fontStyle: isDark ? FontStyle.normal : FontStyle.italic,
                        color: AppColors.pebbleGrey,
                      ),
                ),
              ),
              SizedBox(height: tokens.gapXs),
            ],
          ),
        ),
      ),
    );
  }
}
