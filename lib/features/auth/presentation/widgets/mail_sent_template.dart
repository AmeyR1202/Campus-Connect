import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/core/utils/app_launcher.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_scroll_shell.dart';
import 'package:campus_connect/features/auth/presentation/widgets/orbiting_mail_graphic.dart';
import 'package:flutter/material.dart';

/// Shared DRY template for "Check your inbox / Mail on its way" screens
/// (used by both [VerifyEmailPage] and [ForgotPasswordPage]).
class MailSentTemplate extends StatelessWidget {
  final String graphicCaption;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String email;
  final String leftActionLabel;
  final VoidCallback onLeftActionTap;
  final String rightActionLabel;
  final VoidCallback onRightActionTap;
  final VoidCallback? onBackPressed;
  final bool isLoading;
  final String loadingText;

  const MailSentTemplate({
    super.key,
    required this.graphicCaption,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.email,
    required this.leftActionLabel,
    required this.onLeftActionTap,
    required this.rightActionLabel,
    required this.onRightActionTap,
    this.onBackPressed,
    this.isLoading = false,
    this.loadingText = 'Checking verification...',
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: Stack(
        children: [
          IgnorePointer(
            ignoring: isLoading,
            child: AuthScrollShell(
              dismissKeyboardOnDrag: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Navigation Bar
                  AuthHeader(onBackPressed: onBackPressed),
                  SizedBox(height: tokens.gapMd),

                  // 2. Orbiting Mail Graphic + Caption
                  const Center(child: OrbitingMailGraphic()),
                  SizedBox(height: tokens.gapSm),
                  Center(
                    child: Text(
                      graphicCaption,
                      style: typo.overline.copyWith(
                        fontSize: 10,
                        color: AppColors.stoneGrey,
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.gapLg),

                  // 3. Hero Headline Block
                  AuthHeroHeader(
                    eyebrow: eyebrow,
                    title: title,
                    subtitle: subtitle,
                  ),
                  SizedBox(height: tokens.gapMd),

                  // 4. Highlighted "SENT TO" Card
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.softSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.gapMd,
                      vertical: tokens.gapSm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.microSm,
                      children: [
                        Text(
                          'SENT TO',
                          style: typo.overline.copyWith(
                            color: AppColors.stoneGrey,
                          ),
                        ),
                        Text(
                          email,
                          style: typo.bodyMedium.copyWith(
                            color: AppColors.inkBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.gapMd),

                  // 5. Spam Folder Info Note
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: AppSpacing.iconSm,
                          color: AppColors.stoneGrey,
                        ),
                      ),
                      SizedBox(width: tokens.gapSm),
                      Expanded(
                        child: Text(
                          "Can't find it? Check your spam folder, or resend the email below.",
                          style: typo.bodyMuted.copyWith(
                            height: 1.45,
                            color: AppColors.stoneGrey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),
                  SizedBox(height: tokens.gapMd),

                  // 6. Primary Action: Open mail app
                  AppButton(
                    text: 'Open mail app',
                    variant: AppButtonVariant.dark,
                    trailing: const Icon(
                      Icons.north_east,
                      size: AppSpacing.iconSm,
                    ),
                    onPressed: () async {
                      final launched = await AppLauncher.openMailApp();
                      if (!launched && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No mail app found on this device.',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                  SizedBox(height: tokens.gapMd),

                  // 7. Footer Action Links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onLeftActionTap,
                        child: Text(
                          leftActionLabel,
                          style: typo.label.copyWith(
                            color: AppColors.inkBlack,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.inkBlack,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onRightActionTap,
                        child: Text(
                          rightActionLabel,
                          style: typo.bodyMuted.copyWith(
                            color: AppColors.stoneGrey,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.stoneGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.gapSm),
                ],
              ),
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.whiteOverlay,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      SizedBox(height: tokens.gapSm),
                      Text(
                        loadingText,
                        style: typo.bodyMuted.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
