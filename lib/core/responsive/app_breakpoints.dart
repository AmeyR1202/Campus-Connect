// Pure enums + width/height classifiers

enum AppWidthClass { ultraCompact, compact, medium, expanded }

enum AppHeightClass { compact, regular, expanded }

abstract final class AppBreakpoints {
  static const double ultraCompactWidth = 360; // Folded Z Fold / 5.4" outer
  static const double mediumWidth = 600; // Unfolded inner/Android 16 threshold
  static const double expandedWidth = 840; // Large landscape / tablet
  static const double compactHeight = 700; // Short phones / landscape
  static const double expandedHeight = 840; // S25 Ultra / Pro Max

  // Width classification
  static AppWidthClass widthClassOf(double width) {
    if (width < ultraCompactWidth) return AppWidthClass.ultraCompact;
    if (width < mediumWidth) return AppWidthClass.compact;
    if (width < expandedWidth) return AppWidthClass.medium;
    return AppWidthClass.expanded;
  }

  // Height classification
  static AppHeightClass heightClassOf(double height) {
    if (height < compactHeight) return AppHeightClass.compact;
    if (height < expandedHeight) return AppHeightClass.regular;
    return AppHeightClass.expanded;
  }
}
