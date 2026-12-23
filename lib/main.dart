import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

  // Capture-only: hide the system bars so a store frame is the app and nothing
  // else. Off unless the capture lane passes --dart-define=CAPTURE_BARS=true,
  // and compiled out of release builds, so a shipped app behaves exactly as if
  // this were absent.
  if (!kReleaseMode && const bool.fromEnvironment('CAPTURE_BARS')) {
    // edgeToEdge first: without it the Flutter view is laid out below the status
    // bar inset, and hiding the bar leaves that inset black at the top.
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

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
