import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:flutter/material.dart';

/// Shared responsive scroll-safe shell for authentication and onboarding pages.
///
/// Constrains form width on wide screens, avoids scrolling when content fits,
/// and falls back to scrolling automatically when the soft keyboard opens.
class AuthScrollShell extends StatelessWidget {
  final Widget child;
  final bool dismissKeyboardOnDrag;

  const AuthScrollShell({
    super.key,
    required this.child,
    this.dismissKeyboardOnDrag = true,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.formMaxWidth),
          child: CustomScrollView(
            keyboardDismissBehavior: dismissKeyboardOnDrag
                ? ScrollViewKeyboardDismissBehavior.onDrag
                : ScrollViewKeyboardDismissBehavior.manual,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.horizontalPadding,
                    vertical: tokens.gapSm,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
