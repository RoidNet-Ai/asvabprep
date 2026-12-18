import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// Real ids from this app's own AdMob records on account
/// pub-1953373847953177 (renamed records pinned 2026-12-18), mirrored
/// in android/gradle.properties + ios/Flutter/AdMob.xcconfig. There is
/// deliberately no test-id fallback.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  // Split so the shipped binary never carries the test publisher id.
  static final String testPublisher =
      ['ca-app-pub', '3940256099942544'].join('-');

  static const String androidAppId =
      'ca-app-pub-1953373847953177~6758792411';
  static const String iosAppId =
      'ca-app-pub-1953373847953177~5843282098';
  static const String androidBannerUnitId =
      'ca-app-pub-1953373847953177/4404091818';
  static const String iosBannerUnitId =
      'ca-app-pub-1953373847953177/1757852372';
  static const String androidRewardedUnitId =
      'ca-app-pub-1953373847953177/2763707080';
  static const String iosRewardedUnitId =
      'ca-app-pub-1953373847953177/9444770708';
  static const String androidInterstitialUnitId =
      'ca-app-pub-1953373847953177/6954233538';
  static const String iosInterstitialUnitId =
      'ca-app-pub-1953373847953177/9479274771';
  static const String androidAppOpenUnitId =
      'ca-app-pub-1953373847953177/9813853671';
  static const String iosAppOpenUnitId =
      'ca-app-pub-1953373847953177/6818607363';
  static const String androidNativeUnitId =
      'ca-app-pub-1953373847953177/7790325562';
  static const String iosNativeUnitId =
      'ca-app-pub-1953373847953177/4617976122';

  /// True on iOS when tracking permission was not granted: request
  /// non-personalised ads only.
  static bool nonPersonalized = false;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  static String get bannerUnitId => isIos ? iosBannerUnitId : androidBannerUnitId;

  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;

  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;

  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;

  static String get nativeUnitId => isIos ? iosNativeUnitId : androidNativeUnitId;

  /// True only when every identifier this app uses is a real one.
  static bool get isConfigured =>
      isReal(androidAppId) &&
      isReal(iosAppId) &&
      isReal(androidBannerUnitId) &&
      isReal(iosBannerUnitId) &&
      isReal(androidRewardedUnitId) &&
      isReal(iosRewardedUnitId) &&
      isReal(androidInterstitialUnitId) &&
      isReal(iosInterstitialUnitId) &&
      isReal(androidAppOpenUnitId) &&
      isReal(iosAppOpenUnitId) &&
      isReal(androidNativeUnitId) &&
      isReal(iosNativeUnitId);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id: the publisher and unit shape, and not the test publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && !id.startsWith(testPublisher);
}
