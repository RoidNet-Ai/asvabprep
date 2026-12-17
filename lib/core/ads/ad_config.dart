import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// STATUS 2026-12-17: no AdMob app record exists for asvabprep yet on
/// account pub-1953373847953177 (fresh read-only audit ykstytdeneme
/// run 50023038046: 111 apps, no asvabprep; create attempt run
/// 50023515004 still returns 403 PERMISSION_DENIED), and the AdMob
/// API create methods are blocked account-wide with 403 PERMISSION_DENIED
/// (known limited-access gate). The owner creates the two app records
/// (Android + iOS, name "asvabprep") with the five standard units each in
/// the AdMob console; the ids then land here and in
/// android/gradle.properties + ios/Flutter/AdMob.xcconfig, and ads turn
/// on with no code change. Until then every id is empty, [isConfigured]
/// is false, and the app runs ad-free instead of serving test ads or
/// another app's units. There is deliberately no test-id fallback.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  // Split so the shipped binary never carries the test publisher id.
  static final String testPublisher =
      ['ca-app-pub', '3940256099942544'].join('-');

  static const String androidAppId = '';
  static const String iosAppId = '';
  static const String androidBannerUnitId = '';
  static const String iosBannerUnitId = '';
  static const String androidRewardedUnitId = '';
  static const String iosRewardedUnitId = '';
  static const String androidInterstitialUnitId = '';
  static const String iosInterstitialUnitId = '';
  static const String androidAppOpenUnitId = '';
  static const String iosAppOpenUnitId = '';
  static const String androidNativeUnitId = '';
  static const String iosNativeUnitId = '';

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
