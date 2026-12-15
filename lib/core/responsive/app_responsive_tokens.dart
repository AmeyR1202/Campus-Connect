import 'dart:ui';

import 'package:campus_connect/core/responsive/app_breakpoints.dart';
import 'package:equatable/equatable.dart';

class AppResponsiveTokens extends Equatable {
  final AppWidthClass widthClass;
  final AppHeightClass heightClass;

  // Width-driven metrics
  final double horizontalPadding;
  final double formMaxWidth;

  // Typography
  final double heroFontSize;
  final double onboardingHeroSize;

  // Spacing
  final double gapXs;
  final double gapSm;
  final double gapMd;
  final double gapLg;

  // Component dimensions
  final double buttonHeight;
  final double orbitGraphicSize;
  final double iconBadgeSize;

  const AppResponsiveTokens({
    required this.widthClass,
    required this.heightClass,
    required this.horizontalPadding,
    required this.formMaxWidth,
    required this.heroFontSize,
    required this.onboardingHeroSize,
    required this.gapXs,
    required this.gapSm,
    required this.gapMd,
    required this.gapLg,
    required this.buttonHeight,
    required this.orbitGraphicSize,
    required this.iconBadgeSize,
  });

  bool get isWideLayout =>
      widthClass == AppWidthClass.medium ||
      widthClass == AppWidthClass.expanded;

  factory AppResponsiveTokens.resolve(Size safeViewport) {
    final widthClass = AppBreakpoints.widthClassOf(safeViewport.width);

    final heightClass = AppBreakpoints.heightClassOf(safeViewport.height);

    // Width-driven values
    final horizontalPadding = switch (widthClass) {
      AppWidthClass.ultraCompact => 16.0,
      AppWidthClass.compact => 24.0,
      AppWidthClass.medium || AppWidthClass.expanded => 32.0,
    };

    final formMaxWidth = switch (widthClass) {
      AppWidthClass.ultraCompact || AppWidthClass.compact => double.infinity,
      AppWidthClass.medium || AppWidthClass.expanded => 460.0,
    };

    // Height-driven typography
    final heroFontSize = switch (heightClass) {
      AppHeightClass.compact => 36.0,
      AppHeightClass.regular => 44.0,
      AppHeightClass.expanded => 50.0,
    };

    final onboardingHeroSize = switch (heightClass) {
      AppHeightClass.compact => 40.0,
      AppHeightClass.regular => 48.0,
      AppHeightClass.expanded => 54.0,
    };

    // Height-driven spacing
    final gapXs = switch (heightClass) {
      AppHeightClass.compact => 6.0,
      AppHeightClass.regular => 8.0,
      AppHeightClass.expanded => 8.0,
    };

    final gapSm = switch (heightClass) {
      AppHeightClass.compact => 10.0,
      AppHeightClass.regular => 12.0,
      AppHeightClass.expanded => 16.0,
    };

    final gapMd = switch (heightClass) {
      AppHeightClass.compact => 14.0,
      AppHeightClass.regular => 20.0,
      AppHeightClass.expanded => 24.0,
    };

    final gapLg = switch (heightClass) {
      AppHeightClass.compact => 16.0,
      AppHeightClass.regular => 24.0,
      AppHeightClass.expanded => 32.0,
    };

    // Height-driven component dimensions
    final buttonHeight = switch (heightClass) {
      AppHeightClass.compact => 48.0,
      AppHeightClass.regular => 52.0,
      AppHeightClass.expanded => 54.0,
    };

    final orbitGraphicSize = switch (heightClass) {
      AppHeightClass.compact => 104.0,
      AppHeightClass.regular => 124.0,
      AppHeightClass.expanded => 140.0,
    };

    final iconBadgeSize = switch (heightClass) {
      AppHeightClass.compact => 44.0,
      AppHeightClass.regular => 48.0,
      AppHeightClass.expanded => 52.0,
    };

    return AppResponsiveTokens(
      widthClass: widthClass,
      heightClass: heightClass,
      horizontalPadding: horizontalPadding,
      formMaxWidth: formMaxWidth,
      heroFontSize: heroFontSize,
      onboardingHeroSize: onboardingHeroSize,
      gapXs: gapXs,
      gapSm: gapSm,
      gapMd: gapMd,
      gapLg: gapLg,
      buttonHeight: buttonHeight,
      orbitGraphicSize: orbitGraphicSize,
      iconBadgeSize: iconBadgeSize,
    );
  }

  @override
  List<Object?> get props => [
    widthClass,
    heightClass,
    horizontalPadding,
    formMaxWidth,
    heroFontSize,
    onboardingHeroSize,
    gapXs,
    gapSm,
    gapMd,
    gapLg,
    buttonHeight,
    orbitGraphicSize,
    iconBadgeSize,
  ];
}
