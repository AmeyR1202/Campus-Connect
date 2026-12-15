import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class SocialSignInButton extends StatelessWidget {
  final String title;
  final Widget icon;
  final VoidCallback? onPressed;

  const SocialSignInButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDisabled = onPressed == null;

    return Opacity(
      opacity: isDisabled ? 0.5 : 1.0,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.pureWhite,
          foregroundColor: AppColors.pureBlack,
          side: const BorderSide(
            color: AppColors.hairlineBorder,
            width: AppSpacing.borderThin,
          ),
          minimumSize: Size(double.infinity, tokens.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
        child: Row(
          children: [
            // 1. Leading icon at start
            icon,

            // 2. Centered label across available space
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.body.copyWith(
                    color: AppColors.pureBlack,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // 3. Counter-balance matching leading icon width
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}
