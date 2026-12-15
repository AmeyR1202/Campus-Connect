import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centralized external app & URL launching utilities.
class AppLauncher {
  const AppLauncher._();

  static const _channel = MethodChannel('campus_connect/app_launcher');

  /// Opens the device's default mail app inbox (`CATEGORY_APP_EMAIL` on Android,
  /// `message://` on iOS) instead of a blank compose screen.
  ///
  /// Returns `true` if a mail client was launched, or `false` if unavailable
  /// (e.g., on simulators without a configured mail app).
  static Future<bool> openMailApp() async {
    try {
      if (Platform.isAndroid) {
        return await _channel.invokeMethod<bool>('openMailInbox') ?? false;
      }
      if (Platform.isIOS) {
        return await launchUrl(
          Uri(scheme: 'message'),
          mode: LaunchMode.externalApplication,
        );
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
