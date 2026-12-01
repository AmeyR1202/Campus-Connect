import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/utils/app_launcher.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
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
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: Stack(
        children: [
          IgnorePointer(
            ignoring: isLoading,
            child: SafeArea(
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
                          // 1. Top Navigation Bar
                          AuthHeader(onBackPressed: onBackPressed),
                          const SizedBox(height: 24),

                          // 2. Orbiting Mail Graphic + Caption
                          const Center(child: OrbitingMailGraphic()),
                          const SizedBox(height: 16),
                          Center(
                            child: Text(
                              graphicCaption,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.4,
                                color: AppColors.stoneGrey,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // 3. Hero Headline Block
                          AuthHeroHeader(
                            eyebrow: eyebrow,
                            title: title,
                            subtitle: subtitle,
                          ),
                          const SizedBox(height: 28),

                          // 4. Highlighted "SENT TO" Card
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.softSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                const Text(
                                  'SENT TO',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.4,
                                    color: AppColors.stoneGrey,
                                  ),
                                ),
                                Text(
                                  email,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                    color: AppColors.inkBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 5. Spam Folder Info Note
                          const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: AppColors.stoneGrey,
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Can't find it? Check your spam folder, or resend the email below.",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    height: 1.45,
                                    color: AppColors.stoneGrey,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),
                          const SizedBox(height: 24),

                          // 6. Primary Action: Open mail app
                          AppButton(
                            text: 'Open mail app',
                            variant: AppButtonVariant.dark,
                            trailing: const Icon(Icons.north_east, size: 18),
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
                          const SizedBox(height: 20),

                          // 7. Footer Action Links
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: onLeftActionTap,
                                child: Text(
                                  leftActionLabel,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.stoneGrey,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.stoneGrey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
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
                      const SizedBox(height: 14),
                      Text(
                        loadingText,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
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
