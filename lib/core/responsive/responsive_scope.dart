// # InheritedWidget + context.tokens getter
import 'package:campus_connect/core/responsive/app_responsive_tokens.dart';
import 'package:flutter/material.dart';

class ResponsiveScope extends InheritedWidget {
  final AppResponsiveTokens tokens;

  const ResponsiveScope({
    super.key,
    required this.tokens,
    required super.child,
  });

  static AppResponsiveTokens of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ResponsiveScope>();
    assert(scope != null, 'No ResponsiveScope found in widget tree.');
    return scope!.tokens;
  }

  @override
  bool updateShouldNotify(ResponsiveScope oldWidget) =>
      tokens != oldWidget.tokens;
}

extension ResponsiveContextX on BuildContext {
  AppResponsiveTokens get tokens => ResponsiveScope.of(this);
}
