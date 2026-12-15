// Base TextStyle ThemeExtension + context.typo

import 'package:flutter/material.dart';

@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  // Display
  final TextStyle displayHero;
  final TextStyle headlineItalic;

  // Supporting text
  final TextStyle brandTitle;
  final TextStyle overline;

  // Body
  final TextStyle body;
  final TextStyle bodyMedium;
  final TextStyle bodyMuted;

  // UI text
  final TextStyle caption;
  final TextStyle label;
  final TextStyle button;
  final TextStyle input;

  const AppTypography({
    required this.displayHero,
    required this.headlineItalic,
    required this.brandTitle,
    required this.overline,
    required this.body,
    required this.bodyMedium,
    required this.bodyMuted,
    required this.caption,
    required this.label,
    required this.button,
    required this.input,
  });

  // Standard typography configuration
  static const AppTypography standard = AppTypography(
    displayHero: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontWeight: FontWeight.normal,
      height: 1.0,
      letterSpacing: -0.5,
    ),

    headlineItalic: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 22,
      fontStyle: FontStyle.italic,
    ),

    brandTitle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),

    overline: TextStyle(
      fontFamily: 'Inter',
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.4,
    ),

    body: TextStyle(fontFamily: 'Inter', fontSize: 14, height: 1.45),

    bodyMedium: TextStyle(
      fontFamily: 'Inter',
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.4,
    ),

    bodyMuted: TextStyle(fontFamily: 'Inter', fontSize: 13),

    caption: TextStyle(fontFamily: 'Inter', fontSize: 12),

    label: TextStyle(
      fontFamily: 'Inter',
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),

    button: TextStyle(
      fontFamily: 'Inter',
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),

    input: TextStyle(fontFamily: 'Inter', fontSize: 16),
  );

  // Create modified copy
  @override
  AppTypography copyWith({
    TextStyle? displayHero,
    TextStyle? headlineItalic,
    TextStyle? brandTitle,
    TextStyle? overline,
    TextStyle? body,
    TextStyle? bodyMedium,
    TextStyle? bodyMuted,
    TextStyle? caption,
    TextStyle? label,
    TextStyle? button,
    TextStyle? input,
  }) {
    return AppTypography(
      displayHero: displayHero ?? this.displayHero,
      headlineItalic: headlineItalic ?? this.headlineItalic,
      brandTitle: brandTitle ?? this.brandTitle,
      overline: overline ?? this.overline,
      body: body ?? this.body,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodyMuted: bodyMuted ?? this.bodyMuted,
      caption: caption ?? this.caption,
      label: label ?? this.label,
      button: button ?? this.button,
      input: input ?? this.input,
    );
  }

  // Interpolate between two typography configurations
  @override
  AppTypography lerp(covariant ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;

    return AppTypography(
      displayHero: TextStyle.lerp(displayHero, other.displayHero, t)!,
      headlineItalic: TextStyle.lerp(headlineItalic, other.headlineItalic, t)!,
      brandTitle: TextStyle.lerp(brandTitle, other.brandTitle, t)!,
      overline: TextStyle.lerp(overline, other.overline, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
      bodyMuted: TextStyle.lerp(bodyMuted, other.bodyMuted, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      input: TextStyle.lerp(input, other.input, t)!,
    );
  }
}

// Convenient access through BuildContext
extension TypographyContextX on BuildContext {
  AppTypography get typo => Theme.of(this).extension<AppTypography>()!;
}
