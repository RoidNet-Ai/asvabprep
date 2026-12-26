import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ASVAB Prep'**
  String get appName;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'ASVAB Prep Enlist Path 2027'**
  String get homeTitle;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your mission: train for the ASVAB'**
  String get heroTitle;

  /// No description provided for @heroSub.
  ///
  /// In en, this message translates to:
  /// **'Follow the enlistment route, station by station. A simple explanation at every step.'**
  String get heroSub;

  /// No description provided for @sectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sectionsTitle;

  /// No description provided for @freeOf.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} free'**
  String freeOf(int free, int total);

  /// No description provided for @lockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} locked'**
  String lockedCount(int count);

  /// No description provided for @allOpen.
  ///
  /// In en, this message translates to:
  /// **'All questions open'**
  String get allOpen;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch a video, open +10 questions'**
  String get watchAd;

  /// No description provided for @adUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video ads are not ready yet. Please try again later.'**
  String get adUnavailable;

  /// No description provided for @adUnlocked.
  ///
  /// In en, this message translates to:
  /// **'+10 questions opened in this section'**
  String get adUnlocked;

  /// No description provided for @mockExam.
  ///
  /// In en, this message translates to:
  /// **'Timed field test'**
  String get mockExam;

  /// No description provided for @mockSub.
  ///
  /// In en, this message translates to:
  /// **'{count} questions, like the real test pace'**
  String mockSub(int count);

  /// No description provided for @mistakes.
  ///
  /// In en, this message translates to:
  /// **'After-action review'**
  String get mistakes;

  /// No description provided for @mistakesSub.
  ///
  /// In en, this message translates to:
  /// **'{count} questions to fix'**
  String mistakesSub(int count);

  /// No description provided for @noMistakes.
  ///
  /// In en, this message translates to:
  /// **'No mistakes yet. Great work!'**
  String get noMistakes;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Open station'**
  String get practice;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Original practice questions. Not official exam material and not affiliated with the U.S. Department of Defense. Questions are in English.'**
  String get disclaimer;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Your route to enlistment'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'9 stations: arithmetic, math, words, reading, science, mechanical, electronics, auto and shop. One station at a time.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'A briefing for every answer'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Tap any free question to open it. Each answer has a simple explanation, free or Pro.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Start free, earn your rank'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'A big free part in every station. Watch a video to open 10 more questions, or go Pro for everything and no ads.'**
  String get onboarding3Body;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @wrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get wrongAnswer;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Your score'**
  String get score;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passed;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet. Keep going!'**
  String get notYet;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get restart;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionOf(int current, int total);

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full mission'**
  String get paywallTitle;

  /// No description provided for @paywallSub.
  ///
  /// In en, this message translates to:
  /// **'All questions in every section, timed mocks, and no ads. Explanations stay free for everyone.'**
  String get paywallSub;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'Wait, a special offer'**
  String get discountTitle;

  /// No description provided for @discountSub.
  ///
  /// In en, this message translates to:
  /// **'A lower price for the same Pro. This offer shows once.'**
  String get discountSub;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @lifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get lifetime;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restore;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @plansUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans are not available right now. Check your connection and try again.'**
  String get plansUnavailable;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase did not finish. Please try again.'**
  String get purchaseFailed;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active. Everything is open and ads are off.'**
  String get proActive;

  /// No description provided for @proStateDetail.
  ///
  /// In en, this message translates to:
  /// **'Everything is open and ads are off.'**
  String get proStateDetail;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @goPro.
  ///
  /// In en, this message translates to:
  /// **'Go Pro'**
  String get goPro;

  /// No description provided for @proOn.
  ///
  /// In en, this message translates to:
  /// **'Pro active'**
  String get proOn;

  /// No description provided for @sectionArithmetic.
  ///
  /// In en, this message translates to:
  /// **'Arithmetic Reasoning'**
  String get sectionArithmetic;

  /// No description provided for @sectionMath.
  ///
  /// In en, this message translates to:
  /// **'Mathematics Knowledge'**
  String get sectionMath;

  /// No description provided for @sectionWord.
  ///
  /// In en, this message translates to:
  /// **'Word Knowledge'**
  String get sectionWord;

  /// No description provided for @sectionParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph Comprehension'**
  String get sectionParagraph;

  /// No description provided for @sectionScience.
  ///
  /// In en, this message translates to:
  /// **'General Science'**
  String get sectionScience;

  /// No description provided for @sectionMechanical.
  ///
  /// In en, this message translates to:
  /// **'Mechanical Comprehension'**
  String get sectionMechanical;

  /// No description provided for @sectionElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics Information'**
  String get sectionElectronics;

  /// No description provided for @sectionAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto Information'**
  String get sectionAuto;

  /// No description provided for @sectionShop.
  ///
  /// In en, this message translates to:
  /// **'Shop Information'**
  String get sectionShop;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get home;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @freeQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} free questions'**
  String freeQuestions(int count);

  /// No description provided for @totalQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions in all'**
  String totalQuestions(int count);

  /// No description provided for @missionTag.
  ///
  /// In en, this message translates to:
  /// **'MISSION: ENLISTMENT'**
  String get missionTag;

  /// No description provided for @routeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your route: 9 sections'**
  String get routeTitle;

  /// No description provided for @routeSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a station to see its questions.'**
  String get routeSub;

  /// No description provided for @station.
  ///
  /// In en, this message translates to:
  /// **'Station {number}'**
  String station(int number);

  /// No description provided for @briefing.
  ///
  /// In en, this message translates to:
  /// **'Station briefing'**
  String get briefing;

  /// No description provided for @tapQuestion.
  ///
  /// In en, this message translates to:
  /// **'Tap a free question to open it. A locked question needs Pro or a video.'**
  String get tapQuestion;

  /// No description provided for @startDrill.
  ///
  /// In en, this message translates to:
  /// **'Start drill'**
  String get startDrill;

  /// No description provided for @freeTag.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get freeTag;

  /// No description provided for @lockedTag.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get lockedTag;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
