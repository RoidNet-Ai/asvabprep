// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ASVAB Prep';

  @override
  String get homeTitle => 'ASVAB Prep Enlist Path 2027';

  @override
  String get heroTitle => 'Your mission: train for the ASVAB';

  @override
  String get heroSub =>
      'Follow the enlistment route, station by station. A simple explanation at every step.';

  @override
  String get sectionsTitle => 'Sections';

  @override
  String freeOf(int free, int total) {
    return '$free of $total free';
  }

  @override
  String lockedCount(int count) {
    return '$count locked';
  }

  @override
  String get allOpen => 'All questions open';

  @override
  String get watchAd => 'Watch a video, open +10 questions';

  @override
  String get adUnavailable =>
      'Video ads are not ready yet. Please try again later.';

  @override
  String get adUnlocked => '+10 questions opened in this section';

  @override
  String get mockExam => 'Timed field test';

  @override
  String mockSub(int count) {
    return '$count questions, like the real test pace';
  }

  @override
  String get mistakes => 'After-action review';

  @override
  String mistakesSub(int count) {
    return '$count questions to fix';
  }

  @override
  String get noMistakes => 'No mistakes yet. Great work!';

  @override
  String get practice => 'Open station';

  @override
  String get disclaimer =>
      'Original practice questions. Not official exam material and not affiliated with the U.S. Department of Defense. Questions are in English.';

  @override
  String get onboarding1Title => 'Your route to enlistment';

  @override
  String get onboarding1Body =>
      '9 stations: arithmetic, math, words, reading, science, mechanical, electronics, auto and shop. One station at a time.';

  @override
  String get onboarding2Title => 'A briefing for every answer';

  @override
  String get onboarding2Body =>
      'Tap any free question to open it. Each answer has a simple explanation, free or Pro.';

  @override
  String get onboarding3Title => 'Start free, earn your rank';

  @override
  String get onboarding3Body =>
      'A big free part in every station. Watch a video to open 10 more questions, or go Pro for everything and no ads.';

  @override
  String get next => 'Next';

  @override
  String get start => 'Start';

  @override
  String get skip => 'Skip';

  @override
  String get finish => 'Finish';

  @override
  String get correct => 'Correct!';

  @override
  String get wrongAnswer => 'Not quite';

  @override
  String get score => 'Your score';

  @override
  String get passed => 'Passed';

  @override
  String get notYet => 'Not yet. Keep going!';

  @override
  String get restart => 'Back to home';

  @override
  String get timeLeft => 'Time left';

  @override
  String questionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get paywallTitle => 'Unlock the full mission';

  @override
  String get paywallSub =>
      'All questions in every section, timed mocks, and no ads. Explanations stay free for everyone.';

  @override
  String get discountTitle => 'Wait, a special offer';

  @override
  String get discountSub =>
      'A lower price for the same Pro. This offer shows once.';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get lifetime => 'Lifetime';

  @override
  String get bestValue => 'Best value';

  @override
  String get restore => 'Restore purchase';

  @override
  String get close => 'Close';

  @override
  String get plansUnavailable =>
      'Plans are not available right now. Check your connection and try again.';

  @override
  String get purchaseFailed => 'Purchase did not finish. Please try again.';

  @override
  String get proActive => 'Pro is active. Everything is open and ads are off.';

  @override
  String get proStateDetail => 'Everything is open and ads are off.';

  @override
  String get terms => 'Terms of Use';

  @override
  String get privacy => 'Privacy Policy';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get goPro => 'Go Pro';

  @override
  String get proOn => 'Pro active';

  @override
  String get sectionArithmetic => 'Arithmetic Reasoning';

  @override
  String get sectionMath => 'Mathematics Knowledge';

  @override
  String get sectionWord => 'Word Knowledge';

  @override
  String get sectionParagraph => 'Paragraph Comprehension';

  @override
  String get sectionScience => 'General Science';

  @override
  String get sectionMechanical => 'Mechanical Comprehension';

  @override
  String get sectionElectronics => 'Electronics Information';

  @override
  String get sectionAuto => 'Auto Information';

  @override
  String get sectionShop => 'Shop Information';

  @override
  String get home => 'Mission';

  @override
  String get adLabel => 'Ad';

  @override
  String freeQuestions(int count) {
    return '$count free questions';
  }

  @override
  String totalQuestions(int count) {
    return '$count questions in all';
  }

  @override
  String get missionTag => 'MISSION: ENLISTMENT';

  @override
  String get routeTitle => 'Your route: 9 sections';

  @override
  String get routeSub => 'Tap a station to see its questions.';

  @override
  String station(int number) {
    return 'Station $number';
  }

  @override
  String get briefing => 'Station briefing';

  @override
  String get tapQuestion =>
      'Tap a free question to open it. A locked question needs Pro or a video.';

  @override
  String get startDrill => 'Start drill';

  @override
  String get freeTag => 'FREE';

  @override
  String get lockedTag => 'LOCKED';
}
