import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Shared inline footer prompt with a tappable action label
/// (e.g., "Already have an account? Log in").
class AuthFooterLink extends StatelessWidget {
  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;
  final bool underlineAction;
  final bool isDark;
  final TextStyle? promptStyle;
  final TextStyle? actionStyle;

  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
    this.underlineAction = false,
    this.isDark = false,
    this.promptStyle,
    this.actionStyle,
  });

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;
    final defaultPromptColor = isDark
        ? AppColors.textSecondary
        : AppColors.pebbleGrey;
    final defaultActionColor = isDark
        ? AppColors.warmIvory
        : AppColors.inkBlack;

    final resolvedPromptStyle =
        promptStyle ?? typo.bodyMuted.copyWith(color: defaultPromptColor);
    final resolvedActionStyle =
        actionStyle ??
        typo.label.copyWith(
          color: defaultActionColor,
          decoration: underlineAction ? TextDecoration.underline : null,
          decorationColor: underlineAction ? defaultActionColor : null,
        );

    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Text.rich(
          TextSpan(
            text: prompt,
            style: resolvedPromptStyle,
            children: [TextSpan(text: actionLabel, style: resolvedActionStyle)],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
