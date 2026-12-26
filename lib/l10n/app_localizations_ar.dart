// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ASVAB Prep 2027 طريق التجنيد';

  @override
  String get homeTitle => 'ASVAB 2027 طريق التجنيد';

  @override
  String get heroTitle => 'مهمتك: تدرّب لاختبار ASVAB';

  @override
  String get heroSub => 'اتبع مسار التجنيد محطة بعد محطة. شرح بسيط في كل خطوة.';

  @override
  String get sectionsTitle => 'الأقسام';

  @override
  String freeOf(int free, int total) {
    return '$free من $total مجانًا';
  }

  @override
  String lockedCount(int count) {
    return '$count مقفل';
  }

  @override
  String get allOpen => 'كل الأسئلة مفتوحة';

  @override
  String get watchAd => 'شاهد فيديو وافتح +10 أسئلة';

  @override
  String get adUnavailable => 'إعلانات الفيديو ليست جاهزة بعد. حاول لاحقًا.';

  @override
  String get adUnlocked => 'تم فتح +10 أسئلة في هذا القسم';

  @override
  String get mockExam => 'اختبار ميداني بوقت';

  @override
  String mockSub(int count) {
    return '$count سؤالًا بسرعة الاختبار الحقيقي';
  }

  @override
  String get mistakes => 'مراجعة ما بعد المهمة';

  @override
  String mistakesSub(int count) {
    return '$count سؤالًا يحتاج إصلاحًا';
  }

  @override
  String get noMistakes => 'لا أخطاء بعد. عمل رائع!';

  @override
  String get practice => 'افتح المحطة';

  @override
  String get disclaimer =>
      'أسئلة تدريب أصلية. ليست مادة الاختبار الرسمية ولا علاقة لها بوزارة الدفاع الأمريكية. الأسئلة بالإنجليزية.';

  @override
  String get onboarding1Title => 'مسارك نحو التجنيد';

  @override
  String get onboarding1Body =>
      '9 محطات: حساب ورياضيات وكلمات وقراءة وعلوم وميكانيكا وإلكترونيات وسيارات وورشة. محطة واحدة في كل مرة.';

  @override
  String get onboarding2Title => 'إحاطة لكل إجابة';

  @override
  String get onboarding2Body =>
      'اضغط أي سؤال مجاني ليفتح. لكل إجابة شرح بسيط، مجانًا أو مع Pro.';

  @override
  String get onboarding3Title => 'ابدأ مجانًا واصعد في الرتبة';

  @override
  String get onboarding3Body =>
      'جزء مجاني كبير في كل محطة. شاهد فيديو لتفتح 10 أسئلة إضافية، أو اشترك في Pro لفتح كل شيء وبلا إعلانات.';

  @override
  String get next => 'التالي';

  @override
  String get start => 'ابدأ';

  @override
  String get skip => 'تخطي';

  @override
  String get finish => 'إنهاء';

  @override
  String get correct => 'صحيح!';

  @override
  String get wrongAnswer => 'ليس تمامًا';

  @override
  String get score => 'نتيجتك';

  @override
  String get passed => 'ناجح';

  @override
  String get notYet => 'ليس بعد. واصل!';

  @override
  String get restart => 'عودة للرئيسية';

  @override
  String get timeLeft => 'الوقت المتبقي';

  @override
  String questionOf(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String get paywallTitle => 'افتح المهمة كاملة';

  @override
  String get paywallSub =>
      'كل الأسئلة في كل قسم واختبارات بوقت وبلا إعلانات. الشرح يبقى مجانيًا للجميع.';

  @override
  String get discountTitle => 'انتظر، عرض خاص';

  @override
  String get discountSub => 'سعر أقل لنفس Pro. يظهر هذا العرض مرة واحدة.';

  @override
  String get weekly => 'أسبوعي';

  @override
  String get monthly => 'شهري';

  @override
  String get yearly => 'سنوي';

  @override
  String get lifetime => 'مدى الحياة';

  @override
  String get bestValue => 'أفضل قيمة';

  @override
  String get restore => 'استعادة الشراء';

  @override
  String get close => 'إغلاق';

  @override
  String get plansUnavailable =>
      'الخطط غير متاحة الآن. تحقق من الاتصال وحاول مجددًا.';

  @override
  String get purchaseFailed => 'لم يكتمل الشراء. حاول مجددًا.';

  @override
  String get proActive => 'Pro مفعّل. كل شيء مفتوح والإعلانات متوقفة.';

  @override
  String get proStateDetail => 'كل شيء مفتوح والإعلانات متوقفة.';

  @override
  String get terms => 'شروط الاستخدام';

  @override
  String get privacy => 'سياسة الخصوصية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get goPro => 'اشترك في Pro';

  @override
  String get proOn => 'Pro مفعّل';

  @override
  String get sectionArithmetic => 'الاستدلال الحسابي';

  @override
  String get sectionMath => 'معرفة الرياضيات';

  @override
  String get sectionWord => 'معرفة الكلمات';

  @override
  String get sectionParagraph => 'فهم الفقرات';

  @override
  String get sectionScience => 'العلوم العامة';

  @override
  String get sectionMechanical => 'الفهم الميكانيكي';

  @override
  String get sectionElectronics => 'معلومات الإلكترونيات';

  @override
  String get sectionAuto => 'معلومات السيارات';

  @override
  String get sectionShop => 'معلومات الورشة';

  @override
  String get home => 'المهمة';

  @override
  String get adLabel => 'إعلان';

  @override
  String freeQuestions(int count) {
    return '$count سؤالًا مجانيًا';
  }

  @override
  String totalQuestions(int count) {
    return '$count سؤالًا في الكل';
  }

  @override
  String get missionTag => 'المهمة: التجنيد';

  @override
  String get routeTitle => 'مسارك: 9 أقسام';

  @override
  String get routeSub => 'اضغط أي محطة لترى أسئلتها.';

  @override
  String station(int number) {
    return 'المحطة $number';
  }

  @override
  String get briefing => 'إحاطة المحطة';

  @override
  String get tapQuestion =>
      'اضغط سؤالًا مجانيًا ليفتح. السؤال المقفل يحتاج Pro أو فيديو.';

  @override
  String get startDrill => 'ابدأ التدريب';

  @override
  String get freeTag => 'مجاني';

  @override
  String get lockedTag => 'مقفل';
}
