import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/widgets/app_back_button.dart';
import 'package:flutter/material.dart';

/// Shared top navigation bar across authentication screens.
class AuthHeader extends StatelessWidget {
  final bool showBackButton;
  final bool isDark;
  final VoidCallback? onBackPressed;

  const AuthHeader({
    super.key,
    this.showBackButton = true,
    this.isDark = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.warmIvory : const Color(0xFF151515);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (showBackButton)
          AppBackButton(onPressed: onBackPressed, color: textColor)
        else
          const SizedBox(height: 40),
        Text(
          'Campus\nConnect',
          textAlign: TextAlign.right,
          style: TextStyle(
            fontFamily: 'Inter',
            height: 1.05,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

