import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/ads_init.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/config/app_config.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  // Ads start after the first frame: consent (UMP) and tracking (ATT)
  // prompts must not block launch. Unconfigured ids (no AdMob record
  // yet) resolve to AdsState.unconfigured and the app stays ad-free.
  if (AppConfig.adsEnabled && !kIsWeb) {
    unawaited(AdsInit.start().then((state) {
      debugPrint(AdsInit.logLine);
      if (state == AdsState.ready) FullScreenAds.start();
    }));
  }
}
