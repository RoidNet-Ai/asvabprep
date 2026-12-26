// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'ASVAB Prep';

  @override
  String get homeTitle => 'ASVAB Prep Enlist Path 2027';

  @override
  String get heroTitle => 'Tu misión: entrena para el ASVAB';

  @override
  String get heroSub =>
      'Sigue la ruta de alistamiento, estación por estación. Una explicación simple en cada paso.';

  @override
  String get sectionsTitle => 'Secciones';

  @override
  String freeOf(int free, int total) {
    return '$free de $total gratis';
  }

  @override
  String lockedCount(int count) {
    return '$count bloqueadas';
  }

  @override
  String get allOpen => 'Todas las preguntas abiertas';

  @override
  String get watchAd => 'Mira un video y abre +10 preguntas';

  @override
  String get adUnavailable =>
      'Los anuncios de video aún no están listos. Inténtalo más tarde.';

  @override
  String get adUnlocked => '+10 preguntas abiertas en esta sección';

  @override
  String get mockExam => 'Prueba de campo con tiempo';

  @override
  String mockSub(int count) {
    return '$count preguntas, al ritmo del examen real';
  }

  @override
  String get mistakes => 'Revisión de errores';

  @override
  String mistakesSub(int count) {
    return '$count preguntas por corregir';
  }

  @override
  String get noMistakes => 'Sin errores aún. ¡Buen trabajo!';

  @override
  String get practice => 'Abrir estación';

  @override
  String get disclaimer =>
      'Preguntas de práctica originales. No es material oficial del examen ni está afiliado al Departamento de Defensa de EE. UU. Las preguntas están en inglés.';

  @override
  String get onboarding1Title => 'Tu ruta al alistamiento';

  @override
  String get onboarding1Body =>
      '9 estaciones: aritmética, matemáticas, palabras, lectura, ciencia, mecánica, electrónica, autos y taller. Una estación a la vez.';

  @override
  String get onboarding2Title => 'Un informe para cada respuesta';

  @override
  String get onboarding2Body =>
      'Toca cualquier pregunta gratis para abrirla. Cada respuesta tiene una explicación simple, gratis o Pro.';

  @override
  String get onboarding3Title => 'Empieza gratis, sube de rango';

  @override
  String get onboarding3Body =>
      'Una gran parte gratis en cada estación. Mira un video para abrir 10 preguntas más, o pasa a Pro para todo y sin anuncios.';

  @override
  String get next => 'Siguiente';

  @override
  String get start => 'Empezar';

  @override
  String get skip => 'Saltar';

  @override
  String get finish => 'Terminar';

  @override
  String get correct => '¡Correcto!';

  @override
  String get wrongAnswer => 'No exactamente';

  @override
  String get score => 'Tu puntuación';

  @override
  String get passed => 'Aprobado';

  @override
  String get notYet => 'Aún no. ¡Sigue así!';

  @override
  String get restart => 'Volver al inicio';

  @override
  String get timeLeft => 'Tiempo restante';

  @override
  String questionOf(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String get paywallTitle => 'Desbloquea la misión completa';

  @override
  String get paywallSub =>
      'Todas las preguntas de cada sección, exámenes con tiempo y sin anuncios. Las explicaciones siguen gratis para todos.';

  @override
  String get discountTitle => 'Espera, una oferta especial';

  @override
  String get discountSub =>
      'Un precio más bajo por el mismo Pro. Esta oferta se muestra una vez.';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensual';

  @override
  String get yearly => 'Anual';

  @override
  String get lifetime => 'De por vida';

  @override
  String get bestValue => 'Mejor valor';

  @override
  String get restore => 'Restaurar compra';

  @override
  String get close => 'Cerrar';

  @override
  String get plansUnavailable =>
      'Los planes no están disponibles ahora. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get purchaseFailed => 'La compra no terminó. Inténtalo de nuevo.';

  @override
  String get proActive => 'Pro está activo. Todo está abierto y sin anuncios.';

  @override
  String get proStateDetail => 'Todo está abierto y sin anuncios.';

  @override
  String get terms => 'Términos de uso';

  @override
  String get privacy => 'Política de privacidad';

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get goPro => 'Pasar a Pro';

  @override
  String get proOn => 'Pro activo';

  @override
  String get sectionArithmetic => 'Razonamiento aritmético';

  @override
  String get sectionMath => 'Conocimiento matemático';

  @override
  String get sectionWord => 'Conocimiento de palabras';

  @override
  String get sectionParagraph => 'Comprensión de párrafos';

  @override
  String get sectionScience => 'Ciencias generales';

  @override
  String get sectionMechanical => 'Comprensión mecánica';

  @override
  String get sectionElectronics => 'Información electrónica';

  @override
  String get sectionAuto => 'Información de autos';

  @override
  String get sectionShop => 'Información de taller';

  @override
  String get home => 'Misión';

  @override
  String get adLabel => 'Anuncio';

  @override
  String freeQuestions(int count) {
    return '$count preguntas gratis';
  }

  @override
  String totalQuestions(int count) {
    return '$count preguntas en total';
  }

  @override
  String get missionTag => 'MISIÓN: ALISTAMIENTO';

  @override
  String get routeTitle => 'Tu ruta: 9 secciones';

  @override
  String get routeSub => 'Toca una estación para ver sus preguntas.';

  @override
  String station(int number) {
    return 'Estación $number';
  }

  @override
  String get briefing => 'Informe de la estación';

  @override
  String get tapQuestion =>
      'Toca una pregunta gratis para abrirla. Una bloqueada necesita Pro o un video.';

  @override
  String get startDrill => 'Empezar práctica';

  @override
  String get freeTag => 'GRATIS';

  @override
  String get lockedTag => 'BLOQUEADO';
}
