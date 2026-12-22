// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Cada gato tiene una historia';

  @override
  String get navHome => 'Inicio';

  @override
  String get navCats => 'Mis Gatos';

  @override
  String get navMemories => 'Recuerdos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navMyStory => 'Mi Historia';

  @override
  String get fabAddMemory => 'Añadir recuerdo';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Aún no tienes recuerdos...';

  @override
  String get homeEmptyDesc =>
      'Los pequeños momentos que compartes con tus gatos acabarán convirtiéndose en tu propia historia.';

  @override
  String get homeEmptyAddMemory => 'Añadir tu primer recuerdo';

  @override
  String get homeEmptyAddCat => 'Añadir tu primer gato';

  @override
  String get homeCatsSectionTitle => 'Tus gatos';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count historias felinas',
      one: '1 historia felina',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Recuerdos recientes';

  @override
  String get homeRecentMemoriesViewAll => 'Ver todo';

  @override
  String get homeCatsNoMemoriesTitle => 'Tus gatos están aquí.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Guarda el primer recuerdo que compartas con ellos.';

  @override
  String get catsTitle => 'Mis gatos';

  @override
  String get catsActionNewCat => 'Nuevo gato';

  @override
  String get catsSubtitleDefault => 'Pequeñas historias que tocan tu vida.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Tocando tu vida: $summary';
  }

  @override
  String get catsFilterAll => 'Todos';

  @override
  String get catsFilterHome => 'En casa';

  @override
  String get catsFilterStreet => 'Callejeros';

  @override
  String get catsEmptyTitle => 'Aún no tienes un gato.';

  @override
  String get catsEmptyDesc =>
      'Comienza tu historia añadiendo un gato de tu vida.';

  @override
  String get catsEmptyAddCat => 'Añadir tu primer gato';

  @override
  String get catsFilterEmptyHome => 'Aún no has añadido un gato de casa.';

  @override
  String get catsFilterEmptyHomeCta => 'Añadir gato de casa';

  @override
  String get catsFilterEmptyStreet => 'Aún no has añadido un gato callejero.';

  @override
  String get catsFilterEmptyStreetCta => 'Añadir gato callejero';

  @override
  String get catsFilterEmptyAll => 'No se encontraron gatos.';

  @override
  String get catsFilterEmptyAllCta => 'Añadir gato';

  @override
  String get catTypeHome => 'Gato de casa';

  @override
  String get catTypeStreet => 'Gato callejero';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recuerdos',
      one: '1 recuerdo',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount en casa · $streetCount callejeros';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gatos',
      one: '1 gato',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Foto de $name';
  }

  @override
  String get addCatTitle => 'Añadir gato';

  @override
  String get addCatSubtitle => 'Su historia comienza aquí.';

  @override
  String get editCatTitle => 'Editar gato';

  @override
  String get editCatSubtitle => 'Actualizar los detalles.';

  @override
  String get catNameLabel => 'Nombre del gato';

  @override
  String get catNameHint => 'p. ej. Minnoş';

  @override
  String get catNameRequired => 'Por favor, introduce el nombre del gato.';

  @override
  String get catNoteLabel => 'Nota personal';

  @override
  String get catNoteHint => 'Un poco sobre este gato...';

  @override
  String get catPhotoLabel => 'Foto';

  @override
  String get catTypeLabel => 'Tipo de gato';

  @override
  String get catTypeHomeDesc => 'Tu compañero en casa';

  @override
  String get catTypeStreetDesc => 'Tu amigo de la calle';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get changePhoto => 'Cambiar';

  @override
  String get removePhoto => 'Quitar';

  @override
  String get addPhotoSemantic => 'Añadir foto del gato';

  @override
  String get selectedPhotoSemantic => 'Foto del gato seleccionada';

  @override
  String get changePhotoSemantic => 'Cambiar foto';

  @override
  String get removePhotoSemantic => 'Quitar foto';

  @override
  String get memoriesTitle => 'Recuerdos';

  @override
  String get memoriesSubtitle => 'Archivo de los pequeños momentos de tu vida.';

  @override
  String get memoriesFilterAll => 'Todos';

  @override
  String get memoriesEmptyTitle => 'Aún no hay recuerdos.';

  @override
  String get memoriesEmptyDesc =>
      'Empieza a guardar los pequeños momentos que compartes con tus gatos.';

  @override
  String get memoriesGlobalEmptyTitle => 'Aún no tienes recuerdos.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Los pequeños momentos con tus gatos se reunirán aquí.';

  @override
  String get memoriesGlobalEmptyCta => 'Añadir tu primer recuerdo';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Aún no hay recuerdos para $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Guarda un pequeño recuerdo vivido con él.';

  @override
  String get memoriesFilterEmptyCta => 'Añadir recuerdo';

  @override
  String get memoriesErrorTitle => 'No se pudieron cargar los recuerdos';

  @override
  String get memoriesErrorDesc =>
      'Ocurrió un error al cargar los recuerdos. Inténtalo de nuevo.';

  @override
  String get memoriesErrorRetry => 'Reintentar';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Abrir recuerdo guardado con $catName';
  }

  @override
  String get addMemoryTitle => 'Añadir recuerdo';

  @override
  String get addMemorySubtitle => 'Guarda un pequeño recuerdo de hoy.';

  @override
  String get editMemoryTitle => 'Editar recuerdo';

  @override
  String get editMemorySubtitle => 'Actualizar este recuerdo.';

  @override
  String get memoryNoteLabel => 'Nota';

  @override
  String get memoryNoteHint => '¿Qué pasó?';

  @override
  String get memoryNoteHintLong =>
      '¿Qué pasó hoy? p. ej. Hoy volvió a quedarse dormido junto a la ventana...';

  @override
  String get memoryWhoWith => '¿Con quién?';

  @override
  String get memoryPhotoSectionTitle => 'Una foto que te recuerde este momento';

  @override
  String get memoryWhatHappened => '¿Qué pasó?';

  @override
  String get memoryCatMoodSection => 'Su estado de ánimo';

  @override
  String get memoryUserMoodSection => '¿Cómo te sentiste?';

  @override
  String get memoryWhenSection => '¿Cuándo?';

  @override
  String get memorySaved => 'Guardado ✓';

  @override
  String get memorySelectCat => 'Seleccionar gato';

  @override
  String get memoryCatRequired =>
      'Por favor, selecciona un gato para este recuerdo.';

  @override
  String get memoryPhotoLabel => 'Foto';

  @override
  String get memoryCatMoodLabel => 'Ánimo del gato';

  @override
  String get memoryUserMoodLabel => 'Tu ánimo';

  @override
  String get memoryDateLabel => 'Fecha';

  @override
  String get memoryTimeLabel => 'Hora';

  @override
  String get memoryDetailTitle => 'Detalle del recuerdo';

  @override
  String get memoryNotFoundTitle => 'Recuerdo no encontrado';

  @override
  String get memoryNotFoundDesc =>
      'Este recuerdo ya no está disponible o puede haber sido eliminado.';

  @override
  String get memoryMoodSectionTitle => 'Estado de ánimo';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Su ánimo: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Tu ánimo: $mood';
  }

  @override
  String get catDetailTitle => 'Historia del gato';

  @override
  String get catNotFoundTitle => 'Gato no encontrado';

  @override
  String get catNotFoundDesc =>
      'Esta historia ya no está disponible o puede haber sido eliminada.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Pequeños momentos que compartieron juntos. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Esta historia comenzará con su primer recuerdo.';

  @override
  String get catDetailMemoryCountSingle => '1 pequeño momento aquí.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count pequeños momentos aquí.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Recuerdos';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recuerdos guardados',
      one: '1 recuerdo guardado',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'La historia acaba de empezar.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Aquí puedes guardar el primer pequeño momento que compartiste con este gato.';

  @override
  String get catDetailEmptyMemoriesCta => 'Añadir primer recuerdo';

  @override
  String get catDetailActionAddMemory => 'Añadir recuerdo';

  @override
  String get catDetailNoteTitle => 'Nota';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Foto de $name';
  }

  @override
  String get catDetailBackSemantic => 'Volver desde los detalles del gato';

  @override
  String get catDetailDeleteSemantic => 'Eliminar gato';

  @override
  String get catDetailEditSemantic => 'Editar gato';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileGreetingPrefix => 'Hola';

  @override
  String get profileDefaultTitle => 'Tu Historia';

  @override
  String get profileSubtitle => 'Este es tu rincón personal en Meowoirs.';

  @override
  String get profileEditButton => 'Editar Perfil';

  @override
  String get profileEditDialogTitle => 'Editar Perfil';

  @override
  String get profileNicknameLabel => 'Apodo';

  @override
  String get profileNicknameHint => 'p. ej. Luna';

  @override
  String get profileSelectAvatar => 'Elegir Avatar';

  @override
  String get profileSave => 'Guardar';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get favoriteCatTitle => 'Gato favorito';

  @override
  String get favoriteCatChange => 'Cambiar gato favorito';

  @override
  String get favoriteCatSelect => 'Seleccionar gato favorito';

  @override
  String get favoriteCatEmptyTitle => 'Aún no tienes un gato favorito.';

  @override
  String get favoriteCatEmptyCta => 'Añadir Primer Gato';

  @override
  String get favoriteCatNoneSelected => 'Ningún gato favorito seleccionado.';

  @override
  String get favoriteCatDialogTitle => 'Seleccionar Gato Favorito';

  @override
  String get myStoryTitle => 'Mi historia';

  @override
  String get myStorySubtitle =>
      'Pequeños momentos reunidos entre tú y tus gatos.';

  @override
  String get myStoryViewAll => 'Ver Historia Completa';

  @override
  String get myStoryYourStory => 'Tu Meowoirs';

  @override
  String get myStoryCatsSection => 'Tus gatos';

  @override
  String get myStorySeeAll => 'Ver todo';

  @override
  String get myStoryMostRememberedTitle => 'Más recordado';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recuerdos guardados',
      one: '1 recuerdo guardado',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Momento reciente';

  @override
  String get myStoryBeginningTitle => 'Tu primer momento en Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Tu historia comenzará aquí.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Los pequeños momentos compartidos con tus gatos se convertirán en tu propia historia con el tiempo.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Añadir primer recuerdo';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Añadir primer gato';

  @override
  String get myStoryPartialEmptyTitle => 'Aún no hay recuerdos que contar.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Tus gatos están aquí. Guarda el primer pequeño momento que compartiste con ellos.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Añadir primer recuerdo';

  @override
  String get myStoryErrorTitle => 'No se pudo cargar tu historia';

  @override
  String get myStoryErrorDesc => 'Ocurrió un problema al cargar tu historia.';

  @override
  String get myStoryErrorRetry => 'Reintentar';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, gato más recordado. $count recuerdos.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Tu primer momento en Meowoirs: $date';
  }

  @override
  String get statCats => 'Gatos';

  @override
  String get statMemories => 'Recuerdos';

  @override
  String get statHome => 'Casa';

  @override
  String get statStreet => 'Calle';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsPrivacyLegal => 'Privacidad y legal';

  @override
  String get settingsPrivacyPolicy => 'Política de Privacidad';

  @override
  String get settingsTermsOfService => 'Términos de Servicio';

  @override
  String get settingsAdPrivacy => 'Privacidad de Anuncios';

  @override
  String get privacyPendingTitle => 'Información';

  @override
  String get privacyPendingDesc =>
      'Nuestros términos y políticas estarán disponibles en línea próximamente.';

  @override
  String get umpNotRequired =>
      'Las opciones de privacidad no son requeridas en su región o sesión actual.';

  @override
  String get umpPrivacySubtitle =>
      'Administrar preferencias y permisos de anuncios';

  @override
  String get settingsLanguage => 'Idioma de la Aplicación';

  @override
  String get settingsAppLanguage => 'Idioma de la aplicación';

  @override
  String get settingsReachUs => 'Contáctanos';

  @override
  String get reachUsThankYouTitle => 'Gracias por usar Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'Nos alegra que cada pequeño recuerdo se convierta en una historia contigo.';

  @override
  String get reachUsActionSuggestion => 'Enviar Sugerencia';

  @override
  String get reachUsActionBug => 'Informar de un Error';

  @override
  String get reachUsActionContact => 'Escríbenos';

  @override
  String get reachUsNoEmailApp =>
      'No se encontró ninguna aplicación de correo en este dispositivo.';

  @override
  String get settingsApp => 'Aplicación';

  @override
  String versionFormat(String version) {
    return 'Versión $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Versión $version (Compilación $build)';
  }

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionSaveChanges => 'Guardar cambios';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get loading => 'Cargando...';

  @override
  String get deleteCatTitle => '¿Seguro que quieres eliminar este gato?';

  @override
  String get deleteCatMessage =>
      'Se eliminará el perfil del gato. Se conservarán los recuerdos guardados.';

  @override
  String get deleteMemoryTitle => '¿Seguro que quieres eliminar este recuerdo?';

  @override
  String get deleteMemoryMessage =>
      'Este recuerdo se eliminará permanentemente.';

  @override
  String get errorGenericOperation =>
      'Ocurrió un error durante la operación. Por favor, inténtalo de nuevo.';

  @override
  String get catSaveError =>
      'Ocurrió un error al guardar el gato. Por favor, inténtalo de nuevo.';

  @override
  String get memorySaveError =>
      'Ocurrió un error al guardar el recuerdo. Por favor, inténtalo de nuevo.';

  @override
  String get catDeleteError =>
      'Ocurrió un error al eliminar el gato. Por favor, inténtalo de nuevo.';

  @override
  String get memoryDeleteError =>
      'Ocurrió un error al eliminar el recuerdo. Por favor, inténtalo de nuevo.';

  @override
  String get photoLoadFailed => 'No se pudo cargar la foto';

  @override
  String get legalViewOnline => 'Ver en línea';

  @override
  String get legalDocumentClose => 'Cerrar';

  @override
  String get legalDataDeletion => 'Datos y eliminación';

  @override
  String get legalThirdParty => 'Servicios de terceros';

  @override
  String get legalAdvertisingConsent => 'Publicidad y consentimiento';

  @override
  String get legalDisclaimer => 'Aviso legal';

  @override
  String get legalDocumentLoadError => 'No se pudo cargar el documento.';

  @override
  String get legalDocumentRetry => 'Reintentar';

  @override
  String get onboardingSkip => 'OMITIR';

  @override
  String get onboardingContinue => 'Continuar →';

  @override
  String get onboardingStep1Chap => 'VOLUMEN I — CAPÍTULO 01';

  @override
  String get onboardingStep1Badge => 'LUZ DE LA MAÑANA';

  @override
  String get onboardingStep1Quote => '«Como un susurro silencioso...»';

  @override
  String get onboardingStep1Intro => 'NOTA INTRODUCTORIA';

  @override
  String get onboardingStep1IntroSub => 'APERTURA';

  @override
  String get onboardingStep1Title => 'Cada gato tiene una historia.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs es tu espacio personal para guardar los pequeños momentos, fotos e historias que compartes con tus gatos.';

  @override
  String get onboardingStep1FeatureTitle => 'Crea tu archivo personal';

  @override
  String get onboardingStep1FeatureDesc =>
      'Construye tu propio archivo de recuerdos con fotos, notas y pequeños momentos.';

  @override
  String get onboardingStep1Footer1 => 'ARCHIVO MEOWOIRS';

  @override
  String get onboardingStep1Footer2 => 'PRIMERA PÁGINA';

  @override
  String get onboardingStep2Chap => 'CAPÍTULO II — FRAGMENTOS DE DIARIO';

  @override
  String get onboardingStep2Title => 'Guarda los pequeños momentos.';

  @override
  String get onboardingStep2Subtitle =>
      'Una foto, unas pocas palabras y el sentimiento de ese momento.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Sueño matutino';

  @override
  String get onboardingStep2Date => '14 de octubre';

  @override
  String get onboardingStep2Mood => 'Pacífico';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs convierte los momentos ordinarios en pequeñas historias que no querrás olvidar.';

  @override
  String get onboardingStep2Footer1 => 'ARCHIVO PERSONAL';

  @override
  String get onboardingStep2Footer2 => 'PEQUEÑOS MOMENTOS';

  @override
  String get onboardingStep3Chap => 'CAPÍTULO III — EN TU HISTORIA';

  @override
  String get onboardingStep3Title => 'Cada gato puede estar en tu historia.';

  @override
  String get onboardingStep3Desc =>
      'Desde el gato en tu hogar hasta un amigo que conociste en la calle, guarda los pequeños momentos que tocan tu vida.';

  @override
  String get onboardingStep3HomeBadge => 'EN CASA';

  @override
  String get onboardingStep3HomeTitle => 'La historia de nuestro hogar';

  @override
  String get onboardingStep3StreetBadge => 'HISTORIA DE LA CALLE';

  @override
  String get onboardingStep3StreetTitle => 'Espíritu de la calle';

  @override
  String get onboardingStep3StreetSubtitle => 'Olive — Viejo amigo del barrio';

  @override
  String get onboardingStep3FeatureTitle => 'En casa o en la calle';

  @override
  String get onboardingStep3FeatureDesc =>
      'Incluye a los gatos de tu hogar o a los que conoces en la calle en tu propia historia.';

  @override
  String get onboardingStep3Footer1 => 'ARCHIVO MEOWOIRS';

  @override
  String get onboardingStep3Footer2 => 'CADA GATO';

  @override
  String get onboardingStep4Chap => 'CAPÍTULO IV • PRIVACIDAD Y CONFIANZA';

  @override
  String get onboardingStep4Title => 'Tu historia es tuya.';

  @override
  String get onboardingStep4Desc =>
      'Tus recuerdos y fotos permanecen en tu dispositivo. Meowoirs no los almacena en sus servidores y no requiere una cuenta ni sincronización en la nube.';

  @override
  String get onboardingStep4FeatureTitle => 'Permanece en tu dispositivo';

  @override
  String get onboardingStep4FeatureDesc =>
      'Tus perfiles de gatos, fotos, notas y recuerdos se almacenan localmente en tu dispositivo.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'He leído y acepto la Política de Privacidad.';

  @override
  String get onboardingStep4PrivacyLink => 'Política de Privacidad';

  @override
  String get onboardingStep4TermsCheckbox =>
      'He leído y acepto los Términos de Servicio.';

  @override
  String get onboardingStep4TermsLink => 'Términos de Servicio';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'He leído y acepto la Política de Privacidad y los Términos de Servicio.';

  @override
  String get onboardingStep4Start => 'Iniciar Meowoirs →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • ARCHIVO PERSONAL';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Gato naranja cálido';

  @override
  String get avatarDescSageCat => 'Gato salvia sereno';

  @override
  String get avatarDescLavenderCat => 'Gato lavanda soñador';

  @override
  String get avatarDescCuriousCat => 'Gato curioso';

  @override
  String get avatarDescCozyCat => 'Gato dormido acogedor';

  @override
  String get avatarDescGentlePaw => 'Huella suave de gato';

  @override
  String get avatarDescStarGazer => 'Gato mirando las estrellas';

  @override
  String get avatarDescBookCat => 'Gato lector';

  @override
  String get avatarDescSunlitCat => 'Gato al sol';

  @override
  String get avatarDescWhiskerHeart => 'Corazón con bigotes';

  @override
  String get debugPanelUnlocked => 'Panel de desarrollador desbloqueado';

  @override
  String get debugOnboardingCompleted => 'Bienvenida completada';

  @override
  String get debugAcceptedLegalVersion => 'Versión legal aceptada';

  @override
  String get debugResetOnboarding => 'DESARROLLADOR: REINICIAR BIENVENIDA';

  @override
  String get debugOnboardingResetToast => 'Estado de bienvenida restablecido';

  @override
  String get profileNicknamePlaceholder => 'ej: Luna';

  @override
  String get favoriteCatSectionTitle => 'Gato Favorito';

  @override
  String get favoriteCatChangeButton => 'Cambiar Gato Favorito';

  @override
  String get favoriteCatSelectButton => 'Elegir Gato Favorito';

  @override
  String get myStorySectionTitle => 'Mi Historia';

  @override
  String get profileSettingsButton => 'Configuración';

  @override
  String get tooltipBack => 'Volver';

  @override
  String get semanticsSelected => 'seleccionado';

  @override
  String get semanticsNotSelected => 'no seleccionado';

  @override
  String get moodHappy => 'Feliz';

  @override
  String get moodCurious => 'Curioso';

  @override
  String get moodSleepy => 'Somnoliento';

  @override
  String get moodPlayful => 'Juguetón';

  @override
  String get moodCalm => 'Tranquilo';

  @override
  String get moodAffectionate => 'Cariñoso';

  @override
  String get moodPeaceful => 'Pacífico';

  @override
  String get moodNostalgic => 'Nostálgico';

  @override
  String get moodJoyful => 'Alegre';

  @override
  String get moodEmotional => 'Emotivo';

  @override
  String addMemorySelectDate(String date) {
    return 'Seleccionar fecha: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Añadir gato';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Recuerdo de $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Los pequeños momentos que compartes con tus gatos acabarán convirtiéndose en tu propia historia.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Tus gatos están aquí. Guarda el primer pequeño momento que compartas con ellos.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pequeños momentos guardados',
      one: '1 pequeño momento guardado',
    );
    return '$catName tiene $_temp0 aquí.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Has reunido $memoriesCount pequeños momentos con $catsCount amigos. Momentos cálidos en casa y pequeñas historias callejeras juntos.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Has reunido $memoriesCount pequeños momentos con $catsCount gatos. Con el tiempo, estos momentos forman tu historia en Meowoirs.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Política de privacidad';

  @override
  String get legalTitleTermsOfService => 'Términos de servicio';

  @override
  String get legalTitleDataDeletion => 'Política de eliminación de datos';

  @override
  String get legalTitleThirdPartyServices => 'Servicios de terceros';

  @override
  String get legalTitleAdvertisingAndConsent => 'Publicidad y consentimiento';

  @override
  String get legalTitleLegalDisclaimer => 'Aviso legal';

  @override
  String get memoriesViewMenuLabel => 'Vista';

  @override
  String get memoriesViewMenuSemantic => 'Opciones de vista';

  @override
  String get memoriesViewModeTiles => 'Mosaicos';

  @override
  String get memoriesViewModeLargeIcons => 'Iconos grandes';

  @override
  String get memoriesViewModeSmallIcons => 'Iconos pequeños';

  @override
  String get memoriesViewModeList => 'Lista';

  @override
  String get memoriesViewModeContent => 'Contenido';

  @override
  String get profileTryOtherAppsTitle => 'Prueba nuestras otras aplicaciones';

  @override
  String get profileTryOtherAppsSubtitle =>
      'Descubre más aplicaciones de LIMANEX';

  @override
  String get profileComingSoonTitle => 'Próximamente';

  @override
  String get profileComingSoonSubtitle => 'Ver próximas funciones';

  @override
  String get limanexAppsPageTitle => 'Prueba nuestras otras aplicaciones';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Creado con cuidado por LIMANEX. Descubre otras aplicaciones pensadas para ti de nuestro estudio.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organiza tus documentos médicos, sigue tus citas y gestiona recordatorios diarios de medicamentos de forma privada en tu dispositivo.';

  @override
  String get vitaCaseCtaExplore => 'Explorar VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'No se pudo abrir el enlace de la tienda en este dispositivo.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'Vista previa de VitaCase';

  @override
  String get comingSoonPageTitle => 'Próximamente';

  @override
  String get comingSoonHeaderIntro =>
      '¡Nuevas y emocionantes funciones están en camino para hacer que Meowoirs sea aún más especial!';

  @override
  String get comingSoonFeature1Title => 'Collage de recuerdos';

  @override
  String get comingSoonFeature1Desc =>
      'Crea, edita, guarda, vuelve a abrir, elimina y exporta hermosos collages usando de 2 a 6 fotos y tres plantillas, con título, fecha y gato opcionales.';

  @override
  String get comingSoonFeature2Title => 'Cronología felina';

  @override
  String get comingSoonFeature2Desc =>
      'Reúne los recuerdos de un gato en orden cronológico, con navegación por fechas, primeros encuentros y momentos importantes.';

  @override
  String get comingSoonFeature3Title => 'En este día';

  @override
  String get comingSoonFeature3Desc =>
      'Redescubre recuerdos guardados en la misma fecha en años anteriores, trayendo de vuelta fotos antiguas y momentos especiales.';

  @override
  String get comingSoonFeature4Title => 'Nuestra historia';

  @override
  String get comingSoonFeature4Desc =>
      'Una página personal con la fecha en que conociste a tu gato, hitos significativos, fotos seleccionadas y recuerdos especiales.';

  @override
  String get comingSoonFeature5Title => 'Recordatorios de recuerdos';

  @override
  String get comingSoonFeature5Desc =>
      'Recordatorios locales opcionales, preferencias de aviso y notificaciones controladas para volver a visitar recuerdos significativos.';

  @override
  String get comingSoonFeature6Title => 'Mejoras del archivo';

  @override
  String get comingSoonFeature6Desc =>
      'Búsqueda de recuerdos mejorada, filtros por fecha y gato, favoritos y navegación más rápida por el archivo.';

  @override
  String get comingSoonFeature7Title => 'Diseños de recuerdos para compartir';

  @override
  String get comingSoonFeature7Desc =>
      'Más diseños de collage, temas visuales adicionales y formatos de exportación estilo historia para compartir recuerdos seleccionados.';

  @override
  String get comingSoonFeature8Title => 'Herramientas de archivo personal';

  @override
  String get comingSoonFeature8Desc =>
      'Opciones locales de exportación y restauración, mayor integridad de archivos, gestión de almacenamiento y protección contra pérdida de datos.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'He leído y acepto la Política de privacidad.';

  @override
  String get legalConsentExitApp => 'Salir de la app';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Versión legal $version · Vigente desde $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Hemos actualizado nuestra Política de privacidad y Términos de servicio. Revisa y acepta los documentos actualizados para seguir usando Meowoirs.';

  @override
  String get legalConsentGateTitle =>
      'Política de privacidad y Términos actualizados';

  @override
  String get legalConsentReadDocumentHint => 'Toca para leer';

  @override
  String get legalConsentDeclinedNotice =>
      'Es obligatorio aceptar ambos documentos para usar Meowoirs.';

  @override
  String get legalConsentReviewSectionTitle =>
      'Revisar documentos actualizados';

  @override
  String get legalConsentAcceptContinue => 'Aceptar y continuar';

  @override
  String get legalConsentTermsCheckbox =>
      'He leído y acepto los Términos de servicio.';

  @override
  String get legalTitleKvkkNotice => 'Aviso de privacidad KVKK (Turco)';

  @override
  String get legalTitleGdprNotice => 'Aviso de Privacidad RGPD (UE / EEE / RU)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Versión legal $version · Fecha de entrada en vigor: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Volver a Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Gracias por apoyar a Meowoirs. Tus ventajas Premium están desbloqueadas en este dispositivo.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium está activo';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Usa Meowoirs sin banners ni anuncios intersticiales mientras tu suscripción esté activa.';

  @override
  String get premiumBenefitAdFreeTitle => 'Experiencia sin anuncios';

  @override
  String get premiumBenefitCollageDesc =>
      'Accede de inmediato cuando se lance la próxima función de Collage de recuerdos en Meowoirs.';

  @override
  String get premiumBenefitCollageTitle =>
      'Collage de recuerdos (Próximamente)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Desbloquea funciones Premium actuales y futuras tan pronto como estén disponibles.';

  @override
  String get premiumBenefitImmediateTitle => 'Acceso inmediato a Premium';

  @override
  String get premiumBenefitsTitle => 'Qué incluye Premium';

  @override
  String get premiumBillingMonthly => 'Facturación mensual';

  @override
  String get premiumBillingSixMonths => 'Facturación cada 6 meses';

  @override
  String get premiumBillingThreeMonths => 'Facturación cada 3 meses';

  @override
  String get premiumChoosePlanTitle => 'Elige tu plan';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Iniciar prueba de $days días';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Continuar • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Suscribirse';

  @override
  String get premiumEntrySubtitle => 'Sin anuncios y futuras funciones Premium';

  @override
  String get premiumHeroPill => 'Cada gato merece un refugio tranquilo';

  @override
  String get premiumHeroSubtitle =>
      'Apoya a Meowoirs y disfruta de un diario sin anuncios con acceso inmediato a funciones Premium.';

  @override
  String get premiumHeroTitle => 'Guarda tus historias sin interrupciones';

  @override
  String get premiumManageSubscription => 'Gestionar suscripción';

  @override
  String get premiumOfferingsLoading =>
      'Cargando planes de suscripción desde la tienda...';

  @override
  String get premiumOfferingsUnavailable =>
      'Los planes de suscripción de la tienda no están disponibles en este dispositivo ahora.';

  @override
  String get premiumPlanMonthly => 'Mensual';

  @override
  String get premiumPlanSixMonths => '6 meses';

  @override
  String get premiumPlanThreeMonths => '3 meses';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Ya tienes una suscripción activa. Se actualizó tu estado.';

  @override
  String get premiumPurchaseCancelled =>
      'Compra cancelada. No se realizó ningún cargo.';

  @override
  String get premiumPurchaseFailed =>
      'No se pudo completar tu compra en este momento. Inténtalo de nuevo.';

  @override
  String get premiumPurchaseInProgress =>
      'Ya hay otra operación de compra o restauración en curso.';

  @override
  String get premiumPurchaseNetworkError =>
      'Error de red al conectar con la tienda. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get premiumPurchasePending =>
      'Tu compra está pendiente de confirmación de la tienda. Premium se activará automáticamente al completarse.';

  @override
  String get premiumPurchaseSuccess =>
      '¡Bienvenido a Meowoirs Premium! Tu suscripción está activa.';

  @override
  String get premiumRenewalNotice =>
      'Las suscripciones se renuevan automáticamente a menos que se cancelen antes de la renovación en los ajustes de tu cuenta de la tienda según sus reglas.';

  @override
  String get premiumRestoreEmpty =>
      'No se encontró ninguna suscripción Premium activa en esta cuenta.';

  @override
  String get premiumRestoreFailed =>
      'No se pudieron restaurar las compras en este momento. Inténtalo de nuevo.';

  @override
  String get premiumRestorePurchases => 'Restaurar compras';

  @override
  String get premiumRestoreSuccess =>
      'Tu suscripción a Meowoirs Premium ha sido restaurada.';

  @override
  String get premiumTransparencyNotice =>
      'Tus gatos, recuerdos, notas y fotos permanecen siempre en tu dispositivo. Cancelar nunca borra tus datos guardados.';

  @override
  String premiumTrialBadge(int days) {
    return '$days días gratis';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Incluye una prueba gratuita de $days días para cuentas elegibles; después $price por período si no cancelas antes.';
  }

  @override
  String get premiumActiveThanks =>
      '¡Gracias por apoyarnos con el Meowoirs Support Pack! ❤️';

  @override
  String get premiumActiveDescription =>
      'Gracias por ayudarnos a guardar las historias de tus gatos. Tus ventajas Premium ya están contigo.';

  @override
  String get premiumActiveBenefitsTitle => 'Tus ventajas Premium';

  @override
  String get premiumActiveBenefitAdFree => 'Experiencia sin anuncios';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Acceso inmediato a las funciones Premium';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Acceso a nuevas funciones Premium en cuanto se publiquen';

  @override
  String get premiumMembershipTitle => 'Detalles de la suscripción';

  @override
  String get premiumDetailPlan => 'Plan de suscripción';

  @override
  String get premiumDetailStatus => 'Estado de la suscripción';

  @override
  String get premiumDetailNextRenewal => 'Próxima renovación';

  @override
  String get premiumDetailAccessUntil => 'El acceso finaliza el';

  @override
  String get premiumDetailRenewalPrice => 'Precio de renovación';

  @override
  String get premiumStatusActiveRenewing => 'Activa · Renovación automática';

  @override
  String get premiumStatusTrial => 'Prueba gratuita · Renovación automática';

  @override
  String get premiumStatusCancelled =>
      'Cancelada · Activa hasta la fecha de finalización';

  @override
  String get premiumStatusNonRenewing =>
      'Activa · No se renovará automáticamente';

  @override
  String get premiumStatusBillingIssue =>
      'Problema de pago · Revisa tu método de pago';

  @override
  String get premiumDetailsPartial =>
      'Algunos detalles de la suscripción no están disponibles en la tienda ahora. Toca Gestionar suscripción para ver la información actual.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Tu suscripción se renueva automáticamente en cada período de facturación salvo que la canceles. El pago se cobra en tu cuenta de Google Play. Puedes gestionar o cancelar tu suscripción en cualquier momento desde los ajustes de Google Play.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return 'Prueba gratuita de $days días: no se te cobrará durante la prueba. El primer pago ($price) se cobra en tu cuenta de la tienda cuando termina la prueba. Después, la suscripción se renueva $period por $price salvo que la canceles.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'cada mes';

  @override
  String get premiumRenewalPeriodThreeMonths => 'cada 3 meses';

  @override
  String get premiumRenewalPeriodSixMonths => 'cada 6 meses';

  @override
  String get diagnosticsConsentCheckbox =>
      'Permito el envío opcional de informes técnicos de errores y fallos para ayudar a mejorar la estabilidad de la aplicación. Esta preferencia es opcional y puede cambiarse en cualquier momento.';

  @override
  String get settingsDiagnosticsSectionTitle =>
      'Diagnóstico e Informes de Fallos';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Informes Técnicos Opcionales de Errores y Fallos';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Envía solo informes técnicos de fallos y errores para mejorar la estabilidad de la aplicación; tus gatos, recuerdos y fotos nunca se comparten. Puedes desactivarlo en cualquier momento.';

  @override
  String get collageTitle => 'Collage';

  @override
  String get collageCreate => 'Crear collage';

  @override
  String get collageMyCollages => 'Mis collages';

  @override
  String get collageChooseTemplate => 'Elegir plantilla';

  @override
  String get collageChoosePhotos => 'Elegir fotos';

  @override
  String get collageSelectFromMemories => 'Seleccionar de recuerdos';

  @override
  String get collageSelectedPhotos => 'Fotos seleccionadas';

  @override
  String get collageReplacePhoto => 'Reemplazar foto';

  @override
  String get collageRemovePhoto => 'Eliminar foto';

  @override
  String get collageReorderPhotos => 'Reordenar fotos';

  @override
  String get collagePreview => 'Vista previa';

  @override
  String get collageSave => 'Guardar collage';

  @override
  String get collageExportPng => 'Exportar PNG';

  @override
  String get collageShare => 'Compartir collage';

  @override
  String get collageSaveToGallery => 'Guardar en galería';

  @override
  String get collageDelete => 'Eliminar collage';

  @override
  String get collageEmptyArchive => 'Archivo vacío';

  @override
  String get collagePremiumEarlyAccess => 'Acceso anticipado Premium';

  @override
  String get collageComingSoon => 'Próximamente';

  @override
  String get collagePermissionDenied => 'Permiso denegado';

  @override
  String get collageExportFailed => 'Error al exportar';

  @override
  String get collageSharingFailed => 'Error al compartir';

  @override
  String get collageGallerySaveFailed => 'Error al guardar en la galería';

  @override
  String get collageRetry => 'Reintentar';

  @override
  String get collageUnsavedChanges => 'Cambios sin guardar';

  @override
  String get collageDiscardChanges => 'Descartar cambios';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Tus collages de recuerdos de gatos guardados aparecerán aquí.';

  @override
  String get collageDeleteConfirmTitle => '¿Eliminar collage?';

  @override
  String get collageDeleteConfirmMessage =>
      'Esto elimina el collage guardado de Meowoirs. Tus fotos originales de la galería y tus recuerdos no se eliminarán.';

  @override
  String get collageUnsavedChangesMessage =>
      'Tienes cambios sin guardar en el collage. ¿Descartarlos y salir?';

  @override
  String get collageKeepEditing => 'Seguir editando';

  @override
  String get collageSavedSuccess => 'Collage guardado';

  @override
  String get collageExportSuccess => 'PNG exportado';

  @override
  String get collageGallerySaveSuccess => 'Guardado en la galería';

  @override
  String get collageShareSuccess => 'Listo para compartir';

  @override
  String get collageComingSoonDescription =>
      'El collage de recuerdos llegará pronto. Tus recuerdos y fotos permanecen seguros en tu dispositivo.';

  @override
  String get collageEarlyAccessDescription =>
      'Desbloquea el collage de recuerdos ahora con Meowoirs Premium o espera a que se abra el acceso gratuito.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Gratis para todos en $days días';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Gratis para todos en $hours horas';
  }

  @override
  String get collageUnlockWithPremium => 'Desbloquear con Premium';

  @override
  String get collageEntitlementLoading =>
      'Comprobando estado de suscripción...';

  @override
  String get collageEntitlementError =>
      'No se pudo verificar el estado de la suscripción ahora. Tus collages guardados siguen seguros.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'El acceso anticipado está bloqueado en este momento. Aún puedes ver, compartir y guardar tus collages existentes.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max fotos';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Selecciona entre $min y $max fotos para esta plantilla.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count foto(s) seleccionada(s) no caben en esta plantilla y se mantienen en tu selección.';
  }

  @override
  String get collageFromDeviceGallery => 'Galería del dispositivo';

  @override
  String get collageNoMemoryPhotos =>
      'Aún no hay fotos de recuerdos disponibles.';

  @override
  String get collageBrokenPhotoNotice =>
      'Algunos archivos de foto ya no están disponibles en este dispositivo.';

  @override
  String get collageSlotTapHint =>
      'Toca un espacio de foto para reemplazarla o quitarla.';

  @override
  String get collageMoveLeft => 'Mover antes';

  @override
  String get collageMoveRight => 'Mover después';

  @override
  String get collageOpen => 'Abrir';

  @override
  String get collageEdit => 'Editar';

  @override
  String get collageConfirm => 'Confirmar';

  @override
  String get collageCancel => 'Cancelar';

  @override
  String get collageTemplateClassicGrid => 'Cuadrícula clásica';

  @override
  String get collageTemplateTwoPhoto => '2 fotos';

  @override
  String get collageTemplateThreePhoto => '3 fotos';

  @override
  String get collageTemplateFourPhotoGrid => 'Cuadrícula de 4';

  @override
  String get collageTemplateFivePhoto => '5 fotos';

  @override
  String get collageTemplateSixPhoto => '6 fotos';

  @override
  String get collageTemplateVerticalStory => 'Historia vertical';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Tablero de recuerdos';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Crea collages personalizados con tus fotos.';

  @override
  String get profileCollageLaunchPending =>
      'El período de acceso anticipado de 90 días comenzará en la fecha de lanzamiento.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Gratis para todos en ${days}d ${hours}h ${minutes}m';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE SE DESBLOQUEA EN';

  @override
  String get collageCountdownDaysLabel => 'DÍAS';

  @override
  String get collageCountdownHoursLabel => 'HORAS';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'La cuenta regresiva pública aún no ha comenzado. Empezará con el lanzamiento oficial o puedes desbloquearlo ahora con Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Se desbloquea en tu hora local: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Ejemplos de vista previa';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Explora las 9 plantillas con diseños de ejemplo antes de crear el tuyo.';

  @override
  String get collagePreviewModeBadge => 'Modo vista previa';

  @override
  String get collageAccessUnlockedTitle => 'Acceso a Collage desbloqueado';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage ya es gratis para todos. Las imágenes exportadas en cuentas gratuitas incluyen la marca MEOWOIRS.';

  @override
  String get collageBrandingSettingTitle => 'Marca en el collage';

  @override
  String get collageBrandingShow => 'Mostrar marca';

  @override
  String get collageBrandingHide => 'Ocultar marca';

  @override
  String get collageBrandingPremiumDesc =>
      'Elige si los collages exportados incluyen el logotipo y nombre de MEOWOIRS en una esquina aleatoria.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Los collages exportados en cuentas gratuitas siempre incluyen la marca MEOWOIRS. Mejora a Premium para ocultarla.';

  @override
  String get settingsCollageSectionTitle => 'Collage';

  @override
  String get collageUiCanvas => 'Lienzo';

  @override
  String get collageUiLayout => 'Diseño';

  @override
  String get collageUiPhotos => 'Fotos';

  @override
  String get collageUiText => 'Texto';

  @override
  String get collageUiStickers => 'Pegatinas';

  @override
  String get collageUiBorder => 'Borde';

  @override
  String get collageUiPreview => 'Vista previa';

  @override
  String get collageUiUndo => 'Deshacer';

  @override
  String get collageUiRedo => 'Rehacer';

  @override
  String get collageUiSave => 'Guardar';

  @override
  String get collageUiExport => 'Exportar';

  @override
  String get collageUiDuplicate => 'Duplicar';

  @override
  String get collageUiFront => 'Al frente';

  @override
  String get collageUiForward => 'Adelante';

  @override
  String get collageUiBackward => 'Atrás';

  @override
  String get collageUiBack => 'Atrás';

  @override
  String get collageUiDelete => 'Eliminar';

  @override
  String get collageUiBlendMode => 'Modo de mezcla';

  @override
  String get collageUiAddPhotos => 'Añadir fotos';

  @override
  String get collageUiMemories => 'Recuerdos';

  @override
  String get collageUiReplace => 'Reemplazar';

  @override
  String get collageUiSwap => 'Intercambiar';

  @override
  String get collageUiRemove => 'Quitar';

  @override
  String get collageUiCover => 'Cubrir';

  @override
  String get collageUiContain => 'Contener';

  @override
  String get collageUiFill => 'Llenar';

  @override
  String get collageUiZoom => 'Zoom';

  @override
  String get collageUiRotate => 'Rotar';

  @override
  String get collageUiCropTop => 'Recortar arriba';

  @override
  String get collageUiCropBottom => 'Recortar abajo';

  @override
  String get collageUiCropLeft => 'Recortar izquierda';

  @override
  String get collageUiCropRight => 'Recortar derecha';

  @override
  String get collageUiBrightness => 'Brillo';

  @override
  String get collageUiContrast => 'Contraste';

  @override
  String get collageUiSaturation => 'Saturación';

  @override
  String get collageUiWarmth => 'Calidez';

  @override
  String get collageUiVignette => 'Viñeta';

  @override
  String get collageUiAngle => 'Ángulo';

  @override
  String get collageUiAddText => 'Añadir texto';

  @override
  String get collageUiFont => 'Fuente';

  @override
  String get collageUiSize => 'Tamaño';

  @override
  String get collageUiBold => 'Negrita';

  @override
  String get collageUiItalic => 'Cursiva';

  @override
  String get collageUiAlignLeft => 'Izquierda';

  @override
  String get collageUiAlignCenter => 'Centro';

  @override
  String get collageUiAlignRight => 'Derecha';

  @override
  String get collageUiShadow => 'Sombra';

  @override
  String get collageUiOutline => 'Contorno';

  @override
  String get collageUiOutlineColor => 'Color del contorno';

  @override
  String get collageUiSolid => 'Color liso';

  @override
  String get collageUiGradient => 'Degradado';

  @override
  String get collageUiPattern => 'Patrón';

  @override
  String get collageUiImage => 'Imagen';

  @override
  String get collageUiChooseBackgroundPhoto => 'Elegir foto de fondo';

  @override
  String get collageUiClearImage => 'Quitar imagen';

  @override
  String get collageUiCanvasMargin => 'Margen del lienzo';

  @override
  String get collageUiPhotoSpacing => 'Espaciado de fotos';

  @override
  String get collageUiPhotoBorder => 'Borde de foto';

  @override
  String get collageUiPhotoBorderColor => 'Color del borde';

  @override
  String get collageUiCornerRadius => 'Radio de esquina';

  @override
  String get collageUiEmojiStickers => 'Pegatinas de emoji';

  @override
  String get collageUiShapes => 'Formas';

  @override
  String get collageUiShapeColor => 'Color de forma';

  @override
  String get collageUiOverlayBlendMode => 'Modo de mezcla';

  @override
  String get collageUiLayerOrder => 'Orden de capas y acciones';

  @override
  String get collageUiTextCardColors => 'Colores de texto y tarjeta';

  @override
  String get collageUiTextContentLabel =>
      'Texto multilingüe (Unicode compatible)';

  @override
  String get collageUiBackground => 'Fondo';

  @override
  String get collageStudioTitle => 'Estudio de Collage';

  @override
  String get collageStudioHeroTitle => 'Tus recuerdos, bellamente ordenados';

  @override
  String get collageStudioHeroSubtitle =>
      'Explora estilos editoriales curados y hazlos tuyos.';

  @override
  String get collageStudioCreate => 'Crear collage';

  @override
  String get collageStudioExplore => 'Explorar estilos';

  @override
  String get collageStudioFeaturedTitle => 'Estilos destacados';

  @override
  String get collageStudioToolsTitle => 'Herramientas del estudio';

  @override
  String get collageStudioCatAll => 'Todos';

  @override
  String get collageStudioCatEditorial => 'Editorial';

  @override
  String get collageStudioCatLuxury => 'Lujo';

  @override
  String get collageStudioCatStory => 'Historia';

  @override
  String get collageStudioCatFilm => 'Película';

  @override
  String get collageStudioCatMinimal => 'Minimalista';

  @override
  String get collageStudioCatTravel => 'Viajes';

  @override
  String get collageStudioEditDesign => 'Editar este diseño';

  @override
  String get collageStudioDetailLayout => 'Diseño';

  @override
  String get collageStudioDetailStyle => 'Estilo';

  @override
  String get collageStudioDetailAbout => 'Acerca de';

  @override
  String get collageStudioDetailTechniques => 'Técnicas';

  @override
  String get collageStudioSampleNote =>
      'Las vistas previas usan fotos de ejemplo incluidas — tus fotos permanecen privadas.';

  @override
  String get collageStudioGroupPhoto => 'Foto';

  @override
  String get collageStudioGroupText => 'Texto';

  @override
  String get collageStudioGroupLayers => 'Capas';

  @override
  String get collageStudioGroupBackground => 'Fondo';

  @override
  String get collageStudioGroupCreative => 'Creativo';

  @override
  String get collageStudioGroupExport => 'Exportar';

  @override
  String get collageCountdownSecondsLabel => 'SEGUNDOS';

  @override
  String get collageGalleryCountdownTitle => 'La gran revelación';

  @override
  String get collageGalleryFreeDesignBadge => 'GRATIS';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 diseños son gratis para editar para siempre. Premium desbloquea la colección completa.';

  @override
  String get premiumUnlockDialogTitle => 'Desbloquea tu creatividad';

  @override
  String get premiumUnlockDialogDescription =>
      'Desbloquea todos los diseños de collages y disfruta de la experiencia creativa completa de MEOWOIRS.';

  @override
  String get premiumUnlockFeatureTemplates =>
      'Todas las plantillas de collage premium.';

  @override
  String get premiumUnlockFeatureLayouts => 'Diseños creativos exclusivos.';

  @override
  String get premiumUnlockFeatureAdFree => 'Experiencia sin anuncios.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Acceso instantáneo a nuevas funciones.';

  @override
  String get premiumUnlockFeatureBranding => 'Controles de marca premium.';

  @override
  String get premiumUnlockExploreButton => 'Explorar Premium';

  @override
  String get premiumUnlockLaterButton => 'Quizás más tarde';

  @override
  String get premiumUnlockCountdownCaption =>
      'O espera — todos los diseños se desbloquean gratis en:';

  @override
  String get premiumStorekitPreviewBadge =>
      'Vista previa de StoreKit — los precios son valores de prueba del simulador; las compras están desactivadas en esta versión de vista previa.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Versión de vista previa: las compras están desactivadas. Suscribirse funciona en la versión de App Store.';
}
