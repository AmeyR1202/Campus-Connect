import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';

/// Listens to cold-start and warm-start auth deep links from [AppLinks]
/// and translates Firebase out-of-band action URIs into [AuthEvent]s.
class AuthDeepLinkService {
  final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  String? _lastHandledCode;

  AuthDeepLinkService({AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks();

  void init(void Function(AuthEvent event) onAuthEvent) {
    _appLinks
        .getInitialLink()
        .then((uri) {
          if (uri != null) {
            _handleUri(uri, onAuthEvent);
          }
        })
        .catchError((_) {});

    _linkSubscription?.cancel();
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) => _handleUri(uri, onAuthEvent),
      onError: (_) {},
    );
  }

  void _handleUri(Uri uri, void Function(AuthEvent event) onAuthEvent) {
    final params = _extractActionParams(uri);
    final mode = params.mode;
    final oobCode = params.oobCode;
    if (mode == null || oobCode == null || oobCode.isEmpty) return;
    if (_lastHandledCode == oobCode) return;

    _lastHandledCode = oobCode;
    switch (mode) {
      case 'verifyEmail':
        onAuthEvent(AuthEvent.verifyEmailCodeSubmitted(oobCode: oobCode));
      case 'resetPassword':
        onAuthEvent(
          AuthEvent.verifyPasswordResetCodeSubmitted(oobCode: oobCode),
        );
    }
  }

  ({String? mode, String? oobCode}) _extractActionParams(Uri uri) {
    final directMode = uri.queryParameters['mode'];
    final directCode = uri.queryParameters['oobCode'];
    if (directMode != null && directCode != null) {
      return (mode: directMode, oobCode: directCode);
    }

    // Fallback for wrapped links containing nested `link` or `continueUrl`
    for (final key in const ['link', 'continueUrl']) {
      final rawNested = uri.queryParameters[key];
      if (rawNested == null || rawNested.isEmpty) continue;
      final nested = Uri.tryParse(rawNested);
      if (nested == null) continue;
      final nestedMode = nested.queryParameters['mode'];
      final nestedCode = nested.queryParameters['oobCode'];
      if (nestedMode != null && nestedCode != null) {
        return (mode: nestedMode, oobCode: nestedCode);
      }
    }

    return (mode: null, oobCode: null);
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}

