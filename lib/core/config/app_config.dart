import '../ads/ad_config.dart';

/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.asvabprep';
  static const String packageSuffix = 'asvabprep';
  static const String appNameEn = 'ASVAB Prep';
  static const String appNameAr = 'ASVAB Prep 2027 طريق التجنيد';
  static const String storeTitle = 'ASVAB Prep Enlist Path 2027';
  static const String developerName = 'RoidNet';

  // Monetization: free tier + Pro (RevenueCat) + AdMob.
  /// Free tier: 35% of every section, capped at 100 questions per section.
  /// A rewarded ad unlocks 10 more questions in one section, stackable.
  /// Fail-closed: with no RevenueCat key, a configure failure or no
  /// network, paid content stays locked and the free tier stays open;
  /// a cached Pro entitlement still unlocks everything.
  static const double freeFractionPerSection = 0.35;
  static const int freeCapPerSection = 100;
  static const int rewardedUnlockCount = 10;
  static bool get adsEnabled => AdConfig.isConfigured;
  static const bool iapEnabled = true;

  // Exam shape: a short timed mock drawn from the open pool.
  static const int mockQuestionCount = 25;
  static const int mockSecondsPerQuestion = 60;
  static const double mockPassRatio = 0.72;

  // Links (all external links carry UTM tracking).
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';
  static const String appStoreUrl = 'https://apps.apple.com/app/id0000000000';

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static const String whatsappNumber = '+963933025098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    // The app ships three languages and this message had two branches, so a
    // Spanish user tapped contact and got an English message. A branch per
    // language the app declares, and English for anything that is neither.
    final message = switch (languageCode) {
      'ar' => 'السلام عليكم، أتواصل معكم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.',
      'es' => 'Hola, les escribo desde la aplicación ($appName) y quiero consultar por sus servicios de desarrollo de aplicaciones a medida.',
      _ => 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.',
    };
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
