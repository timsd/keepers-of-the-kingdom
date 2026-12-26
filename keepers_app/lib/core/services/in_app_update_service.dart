import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// Google Play Core in-app auto-update helper for Keepers of the Kingdom.
class InAppUpdateService {
  const InAppUpdateService._();

  static bool _checkedThisSession = false;

  static const String packageName = 'com.aliveng.keepersofthekingdom';
  static const String playStoreMarketUri = 'market://details?id=$packageName';
  static const String playStoreWebUri =
      'https://play.google.com/store/apps/details?id=$packageName';

  static Future<void> checkForUpdate({bool force = false}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (_checkedThisSession && !force) return;
    _checkedThisSession = true;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return;
      }
      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
      if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
      }
    } catch (e) {
      debugPrint('[Keepers Update] Check skipped: $e');
    }
  }

  static Future<bool> openPlayStore() async {
    try {
      final market = Uri.parse(playStoreMarketUri);
      if (await canLaunchUrl(market)) {
        return await launchUrl(market, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(
        Uri.parse(playStoreWebUri),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
