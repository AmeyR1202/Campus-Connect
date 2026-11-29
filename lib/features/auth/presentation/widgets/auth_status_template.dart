import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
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
    final bgColor = isDark ? AppColors.pureBlack : AppColors.pureWhite;
    final secondaryColor = isDark
        ? AppColors.textSecondary
        : const Color(0xFF666663);
    final emailColor = isDark ? AppColors.warmIvory : const Color(0xFF151515);
    final borderColor = isDark
        ? AppColors.borderGrey
        : const Color(0xFFE5E5E0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthHeader(
                        showBackButton: showBackButton,
                        isDark: isDark,
                        onBackPressed: onBackPressed,
                      ),
                      const SizedBox(height: 28),

                      // Orbiting Checkmark Badge
                      Center(
                        child: OrbitingMailGraphic(
                          icon: Icons.check_rounded,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          graphicCaption,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                            color: secondaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Hero Headline Block
                      AuthHeroHeader(
                        eyebrow: eyebrow,
                        title: title,
                        subtitle: subtitle,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 24),

                      // Email Hairline Row
                      if (email.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: borderColor, width: 1),
                              bottom: BorderSide(color: borderColor, width: 1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                emailLeadingIcon,
                                size: 18,
                                color: secondaryColor,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  email,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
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
                      const SizedBox(height: 28),

                      // Primary Action
                      AppButton(
                        text: buttonText,
                        variant: isDark
                            ? AppButtonVariant.light
                            : AppButtonVariant.dark,
                        trailing: const Icon(Icons.arrow_forward, size: 18),
                        onPressed: onButtonPressed,
                      ),
                      const SizedBox(height: 18),

                      // Subtle Footer Caption
                      Center(
                        child: Text(
                          footerCaption,
                          style: TextStyle(
                            fontFamily: isDark ? 'Inter' : 'InstrumentSerif',
                            fontSize: isDark ? 10 : 18,
                            fontWeight: isDark
                                ? FontWeight.w500
                                : FontWeight.w400,
                            letterSpacing: isDark ? 1.2 : 0.0,
                            color: const Color(0xFF8E8E8A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

