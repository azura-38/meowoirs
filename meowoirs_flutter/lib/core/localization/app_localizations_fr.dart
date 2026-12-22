// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Chaque chat a une histoire';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCats => 'Mes chats';

  @override
  String get navMemories => 'Souvenirs';

  @override
  String get navProfile => 'Profil';

  @override
  String get navMyStory => 'Mon histoire';

  @override
  String get fabAddMemory => 'Ajouter un souvenir';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Vous n\'avez pas encore de souvenirs...';

  @override
  String get homeEmptyDesc =>
      'Les petits moments partagés avec vos chats finiront par devenir votre propre histoire.';

  @override
  String get homeEmptyAddMemory => 'Ajouter votre premier souvenir';

  @override
  String get homeEmptyAddCat => 'Ajouter votre premier chat';

  @override
  String get homeCatsSectionTitle => 'Vos chats';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histoires de chats',
      one: '1 histoire de chat',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Souvenirs récents';

  @override
  String get homeRecentMemoriesViewAll => 'Tout voir';

  @override
  String get homeCatsNoMemoriesTitle => 'Vos chats sont là.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Gardez le premier souvenir que vous partagez avec eux.';

  @override
  String get catsTitle => 'Mes chats';

  @override
  String get catsActionNewCat => 'Nouveau chat';

  @override
  String get catsSubtitleDefault =>
      'De petites histoires qui touchent votre vie.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Dans votre vie : $summary';
  }

  @override
  String get catsFilterAll => 'Tous';

  @override
  String get catsFilterHome => 'Maison';

  @override
  String get catsFilterStreet => 'Rue';

  @override
  String get catsEmptyTitle => 'Vous n\'avez pas encore de chat.';

  @override
  String get catsEmptyDesc =>
      'Commencez votre histoire en ajoutant un chat de votre vie.';

  @override
  String get catsEmptyAddCat => 'Ajouter votre premier chat';

  @override
  String get catsFilterEmptyHome =>
      'Vous n\'avez pas encore ajouté de chat de maison.';

  @override
  String get catsFilterEmptyHomeCta => 'Ajouter un chat de maison';

  @override
  String get catsFilterEmptyStreet =>
      'Vous n\'avez pas encore ajouté de chat des rues.';

  @override
  String get catsFilterEmptyStreetCta => 'Ajouter un chat des rues';

  @override
  String get catsFilterEmptyAll => 'Aucun chat trouvé.';

  @override
  String get catsFilterEmptyAllCta => 'Ajouter un chat';

  @override
  String get catTypeHome => 'Chat de maison';

  @override
  String get catTypeStreet => 'Chat des rues';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souvenirs',
      one: '1 souvenir',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount maison · $streetCount rue';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '1 chat',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Photo de $name';
  }

  @override
  String get addCatTitle => 'Ajouter un chat';

  @override
  String get addCatSubtitle => 'Son histoire commence ici.';

  @override
  String get editCatTitle => 'Modifier le chat';

  @override
  String get editCatSubtitle => 'Mettre à jour les informations.';

  @override
  String get catNameLabel => 'Nom du chat';

  @override
  String get catNameHint => 'ex. Minnoş';

  @override
  String get catNameRequired => 'Veuillez saisir le nom du chat.';

  @override
  String get catNoteLabel => 'Note personnelle';

  @override
  String get catNoteHint => 'Quelques mots sur ce chat...';

  @override
  String get catPhotoLabel => 'Photo';

  @override
  String get catTypeLabel => 'Type de chat';

  @override
  String get catTypeHomeDesc => 'Votre compagnon à la maison';

  @override
  String get catTypeStreetDesc => 'Votre ami de la rue';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get changePhoto => 'Modifier';

  @override
  String get removePhoto => 'Supprimer';

  @override
  String get addPhotoSemantic => 'Ajouter une photo du chat';

  @override
  String get selectedPhotoSemantic => 'Photo du chat sélectionnée';

  @override
  String get changePhotoSemantic => 'Modifier la photo';

  @override
  String get removePhotoSemantic => 'Supprimer la photo';

  @override
  String get memoriesTitle => 'Souvenirs';

  @override
  String get memoriesSubtitle => 'L\'archive des petits moments de votre vie.';

  @override
  String get memoriesFilterAll => 'Tous';

  @override
  String get memoriesEmptyTitle => 'Pas encore de souvenirs.';

  @override
  String get memoriesEmptyDesc =>
      'Commencez à capturer les petits moments partagés avec vos chats.';

  @override
  String get memoriesGlobalEmptyTitle =>
      'Vous n\'avez pas encore de souvenirs.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Les petits moments passés avec vos chats se rassembleront ici.';

  @override
  String get memoriesGlobalEmptyCta => 'Ajouter votre premier souvenir';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Pas encore de souvenirs pour $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Enregistrez un petit souvenir passé avec lui.';

  @override
  String get memoriesFilterEmptyCta => 'Ajouter un souvenir';

  @override
  String get memoriesErrorTitle => 'Impossible de charger les souvenirs';

  @override
  String get memoriesErrorDesc =>
      'Une erreur est survenue lors du chargement des souvenirs. Veuillez réessayer.';

  @override
  String get memoriesErrorRetry => 'Réessayer';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Ouvrir le souvenir enregistré avec $catName';
  }

  @override
  String get addMemoryTitle => 'Ajouter un souvenir';

  @override
  String get addMemorySubtitle => 'Gardez un petit souvenir d\'aujourd\'hui.';

  @override
  String get editMemoryTitle => 'Modifier le souvenir';

  @override
  String get editMemorySubtitle => 'Mettre à jour ce souvenir.';

  @override
  String get memoryNoteLabel => 'Note';

  @override
  String get memoryNoteHint => 'Que s\'est-il passé ?';

  @override
  String get memoryNoteHintLong =>
      'Que s\'est-il passé aujourd\'hui ? ex. S\'est encore endormi près de la fenêtre...';

  @override
  String get memoryWhoWith => 'Avec qui ?';

  @override
  String get memoryPhotoSectionTitle => 'Une photo qui rappelle ce souvenir';

  @override
  String get memoryWhatHappened => 'Que s\'est-il passé ?';

  @override
  String get memoryCatMoodSection => 'Son humeur';

  @override
  String get memoryUserMoodSection => 'Comment vous sentiez-vous ?';

  @override
  String get memoryWhenSection => 'Quand ?';

  @override
  String get memorySaved => 'Enregistré ✓';

  @override
  String get memorySelectCat => 'Choisir un chat';

  @override
  String get memoryCatRequired =>
      'Veuillez sélectionner un chat pour ce souvenir.';

  @override
  String get memoryPhotoLabel => 'Photo';

  @override
  String get memoryCatMoodLabel => 'Humeur du chat';

  @override
  String get memoryUserMoodLabel => 'Votre humeur';

  @override
  String get memoryDateLabel => 'Date';

  @override
  String get memoryTimeLabel => 'Heure';

  @override
  String get memoryDetailTitle => 'Détail du souvenir';

  @override
  String get memoryNotFoundTitle => 'Souvenir non trouvé';

  @override
  String get memoryNotFoundDesc =>
      'Ce souvenir n\'est plus disponible ou a été supprimé.';

  @override
  String get memoryMoodSectionTitle => 'Humeur';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Son humeur : $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Votre humeur : $mood';
  }

  @override
  String get catDetailTitle => 'Histoire du chat';

  @override
  String get catNotFoundTitle => 'Chat non trouvé';

  @override
  String get catNotFoundDesc =>
      'Cette histoire n\'est plus disponible ou a été supprimée.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'De petits moments partagés ensemble. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Cette histoire commencera avec son premier souvenir.';

  @override
  String get catDetailMemoryCountSingle => '1 petit moment ici.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count petits moments ici.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Souvenirs';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souvenirs enregistrés',
      one: '1 souvenir enregistré',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle =>
      'L\'histoire ne fait que commencer.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Vous pouvez enregistrer ici le premier petit moment partagé avec ce chat.';

  @override
  String get catDetailEmptyMemoriesCta => 'Ajouter un premier souvenir';

  @override
  String get catDetailActionAddMemory => 'Ajouter un souvenir';

  @override
  String get catDetailNoteTitle => 'Note';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Photo de $name';
  }

  @override
  String get catDetailBackSemantic => 'Revenir des détails du chat';

  @override
  String get catDetailDeleteSemantic => 'Supprimer le chat';

  @override
  String get catDetailEditSemantic => 'Modifier le chat';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGreetingPrefix => 'Bonjour';

  @override
  String get profileDefaultTitle => 'Votre histoire';

  @override
  String get profileSubtitle => 'C\'est votre espace personnel dans Meowoirs.';

  @override
  String get profileEditButton => 'Modifier le profil';

  @override
  String get profileEditDialogTitle => 'Modifier le profil';

  @override
  String get profileNicknameLabel => 'Pseudo';

  @override
  String get profileNicknameHint => 'ex. Luna';

  @override
  String get profileSelectAvatar => 'Choisir un avatar';

  @override
  String get profileSave => 'Enregistrer';

  @override
  String get profileCancel => 'Annuler';

  @override
  String get favoriteCatTitle => 'Chat favori';

  @override
  String get favoriteCatChange => 'Changer de chat favori';

  @override
  String get favoriteCatSelect => 'Choisir un chat favori';

  @override
  String get favoriteCatEmptyTitle =>
      'Vous n\'avez pas encore de chat préféré.';

  @override
  String get favoriteCatEmptyCta => 'Ajouter un premier chat';

  @override
  String get favoriteCatNoneSelected => 'Aucun chat préféré sélectionné.';

  @override
  String get favoriteCatDialogTitle => 'Sélectionner le chat préféré';

  @override
  String get myStoryTitle => 'Mon histoire';

  @override
  String get myStorySubtitle =>
      'Petits moments recueillis entre vous et vos chats.';

  @override
  String get myStoryViewAll => 'Voir toute l\'histoire';

  @override
  String get myStoryYourStory => 'Votre Meowoirs';

  @override
  String get myStoryCatsSection => 'Vos chats';

  @override
  String get myStorySeeAll => 'Tout voir';

  @override
  String get myStoryMostRememberedTitle => 'Le plus présent';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souvenirs enregistrés',
      one: '1 souvenir enregistré',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Moment récent';

  @override
  String get myStoryBeginningTitle => 'Votre premier moment dans Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Votre histoire commencera ici.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Les petits moments partagés avec vos chats deviendront votre propre histoire avec le temps.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Ajouter un premier souvenir';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Ajouter un premier chat';

  @override
  String get myStoryPartialEmptyTitle => 'Pas encore de souvenirs à raconter.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Vos chats sont là. Enregistrez le premier petit moment partagé avec eux.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Ajouter un premier souvenir';

  @override
  String get myStoryErrorTitle => 'Impossible de charger votre histoire';

  @override
  String get myStoryErrorDesc =>
      'Un problème est survenu lors du chargement de votre histoire.';

  @override
  String get myStoryErrorRetry => 'Réessayer';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, chat avec le plus de souvenirs. $count souvenirs.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Votre premier moment dans Meowoirs : $date';
  }

  @override
  String get statCats => 'Chats';

  @override
  String get statMemories => 'Souvenirs';

  @override
  String get statHome => 'Maison';

  @override
  String get statStreet => 'Rue';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsPrivacyLegal => 'Confidentialité et mentions légales';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsTermsOfService => 'Conditions d\'utilisation';

  @override
  String get settingsAdPrivacy => 'Confidentialité publicitaire';

  @override
  String get privacyPendingTitle => 'Information';

  @override
  String get privacyPendingDesc =>
      'Nos mentions légales et conditions seront bientôt disponibles en ligne.';

  @override
  String get umpNotRequired =>
      'Les options publicitaires ne sont pas requises pour votre région ou session.';

  @override
  String get umpPrivacySubtitle =>
      'Gérer les préférences et autorisations publicitaires';

  @override
  String get settingsLanguage => 'Langue de l\'application';

  @override
  String get settingsAppLanguage => 'Langue de l\'application';

  @override
  String get settingsReachUs => 'Nous contacter';

  @override
  String get reachUsThankYouTitle => 'Merci d\'utiliser Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'Chaque petit souvenir devient une histoire précieuse grâce à vous.';

  @override
  String get reachUsActionSuggestion => 'Envoyer une suggestion';

  @override
  String get reachUsActionBug => 'Signaler un bogue';

  @override
  String get reachUsActionContact => 'Nous écrire';

  @override
  String get reachUsNoEmailApp =>
      'Aucune application d\'e-mail trouvée sur cet appareil.';

  @override
  String get settingsApp => 'Application';

  @override
  String versionFormat(String version) {
    return 'Version $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Version $version (Build $build)';
  }

  @override
  String get actionEdit => 'Modifier';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionSaveChanges => 'Enregistrer les modifications';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get loading => 'Chargement...';

  @override
  String get deleteCatTitle => 'Voulez-vous vraiment supprimer ce chat ?';

  @override
  String get deleteCatMessage =>
      'Le profil du chat sera supprimé. Les souvenirs enregistrés seront conservés.';

  @override
  String get deleteMemoryTitle =>
      'Voulez-vous vraiment supprimer ce souvenir ?';

  @override
  String get deleteMemoryMessage => 'Ce souvenir sera définitivement supprimé.';

  @override
  String get errorGenericOperation =>
      'Une erreur est survenue lors de l\'opération. Veuillez réessayer.';

  @override
  String get catSaveError =>
      'Une erreur est survenue lors de l\'enregistrement du chat. Veuillez réessayer.';

  @override
  String get memorySaveError =>
      'Une erreur est survenue lors de l\'enregistrement du souvenir. Veuillez réessayer.';

  @override
  String get catDeleteError =>
      'Une erreur est survenue lors de la suppression du chat. Veuillez réessayer.';

  @override
  String get memoryDeleteError =>
      'Une erreur est survenue lors de la suppression du souvenir. Veuillez réessayer.';

  @override
  String get photoLoadFailed => 'La photo n\'a pas pu être chargée';

  @override
  String get legalViewOnline => 'Voir en ligne';

  @override
  String get legalDocumentClose => 'Fermer';

  @override
  String get legalDataDeletion => 'Données et suppression';

  @override
  String get legalThirdParty => 'Services tiers';

  @override
  String get legalAdvertisingConsent => 'Publicité et consentement';

  @override
  String get legalDisclaimer => 'Mentions légales';

  @override
  String get legalDocumentLoadError => 'Impossible de charger le document.';

  @override
  String get legalDocumentRetry => 'Réessayer';

  @override
  String get onboardingSkip => 'PASSER';

  @override
  String get onboardingContinue => 'Continuer →';

  @override
  String get onboardingStep1Chap => 'VOLUME I — CHAPITRE 01';

  @override
  String get onboardingStep1Badge => 'LUMIÈRE MATINALE';

  @override
  String get onboardingStep1Quote => '«Comme un murmure silencieux...»';

  @override
  String get onboardingStep1Intro => 'NOTE INTRODUCTIVE';

  @override
  String get onboardingStep1IntroSub => 'OUVERTURE';

  @override
  String get onboardingStep1Title => 'Chaque chat a une histoire.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs est votre espace personnel pour conserver les petits moments, les photos et les histoires que vous partagez avec vos chats.';

  @override
  String get onboardingStep1FeatureTitle => 'Créez votre archive personnelle';

  @override
  String get onboardingStep1FeatureDesc =>
      'Construisez votre propre archive de souvenirs avec des photos, des notes et des petits moments.';

  @override
  String get onboardingStep1Footer1 => 'ARCHIVE MEOWOIRS';

  @override
  String get onboardingStep1Footer2 => 'PREMIÈRE PAGE';

  @override
  String get onboardingStep2Chap => 'CHAPITRE II — FRAGMENTS DE JOURNAL';

  @override
  String get onboardingStep2Title => 'Gardez les petits moments.';

  @override
  String get onboardingStep2Subtitle =>
      'Une photo, quelques mots et le sentiment de ce moment.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Sommeil matinal';

  @override
  String get onboardingStep2Date => '14 octobre';

  @override
  String get onboardingStep2Mood => 'Paisible';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs transforme les moments ordinaires en petites histoires que vous ne voudrez pas oublier.';

  @override
  String get onboardingStep2Footer1 => 'ARCHIVE PERSONNELLE';

  @override
  String get onboardingStep2Footer2 => 'PETITS MOMENTS';

  @override
  String get onboardingStep3Chap => 'CHAPITRE III — DANS VOTRE HISTOIRE';

  @override
  String get onboardingStep3Title =>
      'Chaque chat peut faire partie de votre histoire.';

  @override
  String get onboardingStep3Desc =>
      'Du chat de votre maison à un ami rencontré dans la rue, gardez les petits moments qui touchent votre vie.';

  @override
  String get onboardingStep3HomeBadge => 'À LA MAISON';

  @override
  String get onboardingStep3HomeTitle => 'L\'histoire de notre maison';

  @override
  String get onboardingStep3StreetBadge => 'HISTOIRE DE RUE';

  @override
  String get onboardingStep3StreetTitle => 'Esprit de la rue';

  @override
  String get onboardingStep3StreetSubtitle => 'Olive — Vieil ami du quartier';

  @override
  String get onboardingStep3FeatureTitle => 'À la maison ou dans la rue';

  @override
  String get onboardingStep3FeatureDesc =>
      'Incluez les chats de votre maison ou ceux que vous rencontrez dans la rue dans votre propre histoire.';

  @override
  String get onboardingStep3Footer1 => 'ARCHIVE MEOWOIRS';

  @override
  String get onboardingStep3Footer2 => 'CHAQUE CHAT';

  @override
  String get onboardingStep4Chap => 'CHAPITRE IV • CONFIDENTIALITÉ & CONFIANCE';

  @override
  String get onboardingStep4Title => 'Votre histoire vous appartient.';

  @override
  String get onboardingStep4Desc =>
      'Vos souvenirs et photos restent sur votre appareil. Meowoirs ne les stocke pas sur ses serveurs et ne nécessite aucun compte ni synchronisation cloud.';

  @override
  String get onboardingStep4FeatureTitle => 'Reste sur votre appareil';

  @override
  String get onboardingStep4FeatureDesc =>
      'Vos profils de chats, photos, notes et souvenirs sont stockés localement sur votre appareil.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'J\'ai lu et j\'accepte la Politique de confidentialité.';

  @override
  String get onboardingStep4PrivacyLink => 'Politique de confidentialité';

  @override
  String get onboardingStep4TermsCheckbox =>
      'J\'ai lu et j\'accepte les Conditions d\'utilisation.';

  @override
  String get onboardingStep4TermsLink => 'Conditions d\'utilisation';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'J\'ai lu et j\'accepte la Politique de confidentialité et les Conditions d\'utilisation.';

  @override
  String get onboardingStep4Start => 'Démarrer Meowoirs →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • ARCHIVE PERSONNELLE';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Chat orange chaleureux';

  @override
  String get avatarDescSageCat => 'Chat sauge serein';

  @override
  String get avatarDescLavenderCat => 'Chat lavande rêveur';

  @override
  String get avatarDescCuriousCat => 'Chat curieux';

  @override
  String get avatarDescCozyCat => 'Chat endormi paisible';

  @override
  String get avatarDescGentlePaw => 'Douce patte de chat';

  @override
  String get avatarDescStarGazer => 'Chat observant les étoiles';

  @override
  String get avatarDescBookCat => 'Chat lecteur';

  @override
  String get avatarDescSunlitCat => 'Chat au soleil';

  @override
  String get avatarDescWhiskerHeart => 'Cœur à moustaches';

  @override
  String get debugPanelUnlocked => 'Panneau développeur déverrouillé';

  @override
  String get debugOnboardingCompleted => 'Bienvenue terminé';

  @override
  String get debugAcceptedLegalVersion => 'Version légale acceptée';

  @override
  String get debugResetOnboarding => 'DÉVELOPPEUR : RÉINITIALISER BIENVENUE';

  @override
  String get debugOnboardingResetToast => 'Statut de bienvenue réinitialisé';

  @override
  String get profileNicknamePlaceholder => 'ex: Luna';

  @override
  String get favoriteCatSectionTitle => 'Chat préféré';

  @override
  String get favoriteCatChangeButton => 'Changer de chat préféré';

  @override
  String get favoriteCatSelectButton => 'Choisir un chat préféré';

  @override
  String get myStorySectionTitle => 'Mon histoire';

  @override
  String get profileSettingsButton => 'Paramètres';

  @override
  String get tooltipBack => 'Retour';

  @override
  String get semanticsSelected => 'sélectionné';

  @override
  String get semanticsNotSelected => 'non sélectionné';

  @override
  String get moodHappy => 'Heureux';

  @override
  String get moodCurious => 'Curieux';

  @override
  String get moodSleepy => 'Endormi';

  @override
  String get moodPlayful => 'Joueur';

  @override
  String get moodCalm => 'Calme';

  @override
  String get moodAffectionate => 'Affectueux';

  @override
  String get moodPeaceful => 'Paisible';

  @override
  String get moodNostalgic => 'Nostalgique';

  @override
  String get moodJoyful => 'Joyeux';

  @override
  String get moodEmotional => 'Ému';

  @override
  String addMemorySelectDate(String date) {
    return 'Choisir la date : $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Ajouter un chat';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Souvenir de $catName : $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Les petits moments partagés avec vos chats finiront par devenir votre propre histoire.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Vos chats sont là. Gardez le premier petit moment que vous partagez avec eux.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count petits moments conservés',
      one: '1 petit moment conservé',
    );
    return '$catName a $_temp0 ici.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Vous avez réuni $memoriesCount petits moments avec $catsCount compagnons. Doux instants à la maison et petites histoires de rue ensemble.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Vous avez réuni $memoriesCount petits moments avec $catsCount chats. Avec le temps, ces instants forment votre histoire Meowoirs.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Politique de confidentialité';

  @override
  String get legalTitleTermsOfService => 'Conditions d\'utilisation';

  @override
  String get legalTitleDataDeletion => 'Politique de suppression des données';

  @override
  String get legalTitleThirdPartyServices => 'Services tiers';

  @override
  String get legalTitleAdvertisingAndConsent =>
      'Publicité et politique de consentement';

  @override
  String get legalTitleLegalDisclaimer => 'Mentions légales';

  @override
  String get memoriesViewMenuLabel => 'Affichage';

  @override
  String get memoriesViewMenuSemantic => 'Options d\'affichage';

  @override
  String get memoriesViewModeTiles => 'Mosaïque';

  @override
  String get memoriesViewModeLargeIcons => 'Grandes icônes';

  @override
  String get memoriesViewModeSmallIcons => 'Petites icônes';

  @override
  String get memoriesViewModeList => 'Liste';

  @override
  String get memoriesViewModeContent => 'Contenu';

  @override
  String get profileTryOtherAppsTitle => 'Essayez nos autres applications';

  @override
  String get profileTryOtherAppsSubtitle =>
      'Découvrez d\'autres applications de LIMANEX';

  @override
  String get profileComingSoonTitle => 'Bientôt disponible';

  @override
  String get profileComingSoonSubtitle => 'Voir les prochaines fonctionnalités';

  @override
  String get limanexAppsPageTitle => 'Essayez nos autres applications';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Conçu avec soin par LIMANEX. Découvrez les autres applications bienveillantes de notre studio.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organisez vos documents médicaux, suivez vos rendez-vous et gérez vos rappels de médicaments en toute confidentialité sur votre appareil.';

  @override
  String get vitaCaseCtaExplore => 'Découvrir VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Impossible d\'ouvrir le lien de la boutique sur cet appareil.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'Aperçu de VitaCase';

  @override
  String get comingSoonPageTitle => 'Bientôt disponible';

  @override
  String get comingSoonHeaderIntro =>
      'De nouvelles fonctionnalités arrivent bientôt pour rendre Meowoirs encore plus spécial !';

  @override
  String get comingSoonFeature1Title => 'Collage de souvenirs';

  @override
  String get comingSoonFeature1Desc =>
      'Créez, modifiez, enregistrez, rouvrez, supprimez et exportez de magnifiques collages avec 2 à 6 photos et trois modèles, avec titre, date et chat associé.';

  @override
  String get comingSoonFeature2Title => 'Chronologie du chat';

  @override
  String get comingSoonFeature2Desc =>
      'Rassemblez les souvenirs d\'un chat par ordre chronologique avec navigation par date, premières rencontres et moments importants.';

  @override
  String get comingSoonFeature3Title => 'Ce jour-là';

  @override
  String get comingSoonFeature3Desc =>
      'Redécouvrez les souvenirs enregistrés à la même date les années précédentes et faites revivre vos moments précieux.';

  @override
  String get comingSoonFeature4Title => 'Notre histoire';

  @override
  String get comingSoonFeature4Desc =>
      'Une page d\'histoire personnelle présentant la date de rencontre avec votre chat, les étapes marquantes, des photos choisies et des souvenirs spéciaux.';

  @override
  String get comingSoonFeature5Title => 'Rappels de souvenirs';

  @override
  String get comingSoonFeature5Desc =>
      'Rappels locaux facultatifs, préférences personnalisées et notifications discrètes pour revisiter vos souvenirs.';

  @override
  String get comingSoonFeature6Title => 'Améliorations des archives';

  @override
  String get comingSoonFeature6Desc =>
      'Recherche améliorée, filtres par date et par chat, favoris et navigation plus rapide dans les archives.';

  @override
  String get comingSoonFeature7Title => 'Créations partageables';

  @override
  String get comingSoonFeature7Desc =>
      'Plus de mises en page de collages, de nouveaux thèmes visuels et des formats d\'exportation de type story pour partager vos souvenirs.';

  @override
  String get comingSoonFeature8Title => 'Outils d\'archivage personnel';

  @override
  String get comingSoonFeature8Desc =>
      'Options d\'exportation et de restauration locales, intégrité des fichiers renforcée, gestion du stockage et protection contre la perte de données.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'J\'ai lu et j\'accepte la Politique de confidentialité.';

  @override
  String get legalConsentExitApp => 'Quitter l\'application';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Version légale $version · En vigueur le $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Nous avons mis à jour notre Politique de confidentialité et nos Conditions d\'utilisation. Veuillez consulter et accepter ces documents pour continuer à utiliser Meowoirs.';

  @override
  String get legalConsentGateTitle =>
      'Politique de confidentialité et Conditions mises à jour';

  @override
  String get legalConsentReadDocumentHint => 'Appuyer pour lire';

  @override
  String get legalConsentDeclinedNotice =>
      'L\'acceptation des deux documents est requise pour utiliser Meowoirs.';

  @override
  String get legalConsentReviewSectionTitle =>
      'Consulter les documents mis à jour';

  @override
  String get legalConsentAcceptContinue => 'Accepter et continuer';

  @override
  String get legalConsentTermsCheckbox =>
      'J\'ai lu et j\'accepte les Conditions d\'utilisation.';

  @override
  String get legalTitleKvkkNotice => 'Notice de confidentialité KVKK (Turc)';

  @override
  String get legalTitleGdprNotice =>
      'Avis de confidentialité RGPD (UE / EEE / R-U)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Version légale $version · Date d\'entrée en vigueur : $status';
  }

  @override
  String get premiumActiveReturnCta => 'Retour à Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Merci pour votre soutien. Vos avantages Premium sont activés sur cet appareil.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium est actif';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Profitez de Meowoirs sans bannières ni interstitiels tant que votre abonnement Premium est actif.';

  @override
  String get premiumBenefitAdFreeTitle => 'Expérience sans publicité';

  @override
  String get premiumBenefitCollageDesc =>
      'Bénéficiez d\'un accès immédiat dès le lancement de la fonction Collage de souvenirs.';

  @override
  String get premiumBenefitCollageTitle => 'Collage de souvenirs (Bientôt)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Débloquez les fonctionnalités Premium actuelles et à venir dès leur sortie.';

  @override
  String get premiumBenefitImmediateTitle => 'Accès Premium immédiat';

  @override
  String get premiumBenefitsTitle => 'Avantages Premium';

  @override
  String get premiumBillingMonthly => 'Facturation mensuelle';

  @override
  String get premiumBillingSixMonths => 'Facturation tous les 6 mois';

  @override
  String get premiumBillingThreeMonths => 'Facturation tous les 3 mois';

  @override
  String get premiumChoosePlanTitle => 'Choisissez votre formule';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Démarrer l\'essai gratuit ($days j)';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Continuer • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'S\'abonner';

  @override
  String get premiumEntrySubtitle =>
      'Sans publicité et futures fonctions Premium';

  @override
  String get premiumHeroPill => 'Chaque chat mérite un refuge paisible';

  @override
  String get premiumHeroSubtitle =>
      'Soutenez Meowoirs pour profiter d\'un journal sans publicité et d\'un accès immédiat aux fonctions Premium.';

  @override
  String get premiumHeroTitle => 'Préservez vos histoires sans interruption';

  @override
  String get premiumManageSubscription => 'Gérer l\'abonnement';

  @override
  String get premiumOfferingsLoading =>
      'Chargement des formules d\'abonnement...';

  @override
  String get premiumOfferingsUnavailable =>
      'Les formules de la boutique sont indisponibles sur cet appareil pour le moment.';

  @override
  String get premiumPlanMonthly => 'Mensuel';

  @override
  String get premiumPlanSixMonths => '6 mois';

  @override
  String get premiumPlanThreeMonths => '3 mois';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Vous possédez déjà un abonnement actif. Votre statut a été actualisé.';

  @override
  String get premiumPurchaseCancelled =>
      'Achat annulé. Aucun montant n\'a été débité.';

  @override
  String get premiumPurchaseFailed =>
      'Impossible de finaliser l\'achat pour le moment. Veuillez réessayer.';

  @override
  String get premiumPurchaseInProgress =>
      'Une autre opération d\'achat ou de restauration est déjà en cours.';

  @override
  String get premiumPurchaseNetworkError =>
      'Erreur réseau lors de la connexion à la boutique. Vérifiez votre connexion et réessayez.';

  @override
  String get premiumPurchasePending =>
      'Votre achat est en attente de confirmation. Premium s\'activera automatiquement après validation.';

  @override
  String get premiumPurchaseSuccess =>
      'Bienvenue dans Meowoirs Premium ! Votre abonnement est actif.';

  @override
  String get premiumRenewalNotice =>
      'Les abonnements se renouvellent automatiquement sauf annulation avant le renouvellement dans les paramètres de votre compte de boutique, selon les règles applicables.';

  @override
  String get premiumRestoreEmpty =>
      'Aucun abonnement Premium actif n\'a été trouvé pour ce compte.';

  @override
  String get premiumRestoreFailed =>
      'Impossible de restaurer les achats pour le moment. Veuillez réessayer.';

  @override
  String get premiumRestorePurchases => 'Restaurer les achats';

  @override
  String get premiumRestoreSuccess =>
      'Votre abonnement Meowoirs Premium a été restauré.';

  @override
  String get premiumTransparencyNotice =>
      'Vos chats, souvenirs, notes et photos restent toujours localement sur votre appareil. La résiliation ne supprime jamais vos souvenirs.';

  @override
  String premiumTrialBadge(int days) {
    return '$days jours d\'essai gratuit';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Inclut un essai gratuit de $days jours si éligible, puis $price par période sauf annulation préalable.';
  }

  @override
  String get premiumActiveThanks =>
      'Merci de nous soutenir avec le Meowoirs Support Pack ! ❤️';

  @override
  String get premiumActiveDescription =>
      'Merci de nous aider à préserver les histoires de vos chats. Vos avantages Premium sont maintenant à vous.';

  @override
  String get premiumActiveBenefitsTitle => 'Vos avantages Premium';

  @override
  String get premiumActiveBenefitAdFree => 'Expérience sans publicité';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Accès immédiat aux fonctions Premium';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Accès aux nouvelles fonctions Premium dès leur sortie';

  @override
  String get premiumMembershipTitle => 'Détails de l\'abonnement';

  @override
  String get premiumDetailPlan => 'Formule d\'abonnement';

  @override
  String get premiumDetailStatus => 'Statut de l\'abonnement';

  @override
  String get premiumDetailNextRenewal => 'Prochain renouvellement';

  @override
  String get premiumDetailAccessUntil => 'Accès jusqu\'au';

  @override
  String get premiumDetailRenewalPrice => 'Prix de renouvellement';

  @override
  String get premiumStatusActiveRenewing =>
      'Actif · Renouvellement automatique';

  @override
  String get premiumStatusTrial => 'Essai gratuit · Renouvellement automatique';

  @override
  String get premiumStatusCancelled => 'Annulé · Actif jusqu\'à la date de fin';

  @override
  String get premiumStatusNonRenewing =>
      'Actif · Pas de renouvellement automatique';

  @override
  String get premiumStatusBillingIssue =>
      'Problème de paiement · Vérifiez votre moyen de paiement';

  @override
  String get premiumDetailsPartial =>
      'Certains détails de l\'abonnement ne sont pas disponibles pour le moment. Touchez Gérer l\'abonnement pour les informations à jour.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Votre abonnement se renouvelle automatiquement à chaque période de facturation, sauf annulation. Le paiement est débité de votre compte Google Play. Vous pouvez gérer ou annuler votre abonnement à tout moment dans les paramètres Google Play.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return 'Essai gratuit de $days jours : aucun montant n\'est débité pendant l\'essai. Le premier paiement ($price) est débité de votre compte de boutique à la fin de l\'essai. L\'abonnement se renouvelle ensuite $period pour $price, sauf annulation.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'chaque mois';

  @override
  String get premiumRenewalPeriodThreeMonths => 'tous les 3 mois';

  @override
  String get premiumRenewalPeriodSixMonths => 'tous les 6 mois';

  @override
  String get diagnosticsConsentCheckbox =>
      'J\'autorise l\'envoi facultatif de rapports techniques d\'erreurs et de plantages pour aider à améliorer la stabilité de l\'application. Cette préférence est facultative et peut être modifiée à tout moment.';

  @override
  String get settingsDiagnosticsSectionTitle =>
      'Diagnostics et Rapports de Plantage';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Rapports Techniques Facultatifs d\'Erreurs et Plantages';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Envoie uniquement des rapports techniques de plantage et d\'erreur pour améliorer la stabilité de l\'application ; vos chats, souvenirs et photos ne sont jamais partagés. Vous pouvez le désactiver à tout moment.';

  @override
  String get collageTitle => 'Collage';

  @override
  String get collageCreate => 'Créer un collage';

  @override
  String get collageMyCollages => 'Mes collages';

  @override
  String get collageChooseTemplate => 'Choisir un modèle';

  @override
  String get collageChoosePhotos => 'Choisir des photos';

  @override
  String get collageSelectFromMemories => 'Sélectionner depuis les souvenirs';

  @override
  String get collageSelectedPhotos => 'Photos sélectionnées';

  @override
  String get collageReplacePhoto => 'Remplacer la photo';

  @override
  String get collageRemovePhoto => 'Retirer la photo';

  @override
  String get collageReorderPhotos => 'Réorganiser les photos';

  @override
  String get collagePreview => 'Aperçu';

  @override
  String get collageSave => 'Enregistrer le collage';

  @override
  String get collageExportPng => 'Exporter en PNG';

  @override
  String get collageShare => 'Partager le collage';

  @override
  String get collageSaveToGallery => 'Enregistrer dans la galerie';

  @override
  String get collageDelete => 'Supprimer le collage';

  @override
  String get collageEmptyArchive => 'Archive vide';

  @override
  String get collagePremiumEarlyAccess => 'Accès anticipé Premium';

  @override
  String get collageComingSoon => 'Bientôt disponible';

  @override
  String get collagePermissionDenied => 'Autorisation refusée';

  @override
  String get collageExportFailed => 'Échec de l\'exportation';

  @override
  String get collageSharingFailed => 'Échec du partage';

  @override
  String get collageGallerySaveFailed =>
      'Échec de l\'enregistrement dans la galerie';

  @override
  String get collageRetry => 'Réessayer';

  @override
  String get collageUnsavedChanges => 'Modifications non enregistrées';

  @override
  String get collageDiscardChanges => 'Ignorer les modifications';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Vos collages de souvenirs de chat enregistrés apparaîtront ici.';

  @override
  String get collageDeleteConfirmTitle => 'Supprimer le collage ?';

  @override
  String get collageDeleteConfirmMessage =>
      'Cela supprime le collage enregistré de Meowoirs. Vos photos originales de la galerie et vos souvenirs ne seront pas supprimés.';

  @override
  String get collageUnsavedChangesMessage =>
      'Vous avez des modifications non enregistrées. Voulez-vous les ignorer et quitter ?';

  @override
  String get collageKeepEditing => 'Continuer l\'édition';

  @override
  String get collageSavedSuccess => 'Collage enregistré';

  @override
  String get collageExportSuccess => 'PNG exporté';

  @override
  String get collageGallerySaveSuccess => 'Enregistré dans la galerie';

  @override
  String get collageShareSuccess => 'Prêt à partager';

  @override
  String get collageComingSoonDescription =>
      'Le collage de souvenirs arrive bientôt. Vos souvenirs et photos restent en sécurité sur votre appareil.';

  @override
  String get collageEarlyAccessDescription =>
      'Débloquez le collage de souvenirs dès maintenant avec Meowoirs Premium ou attendez l\'accès gratuit.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Gratuit pour tous dans $days jours';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Gratuit pour tous dans $hours heures';
  }

  @override
  String get collageUnlockWithPremium => 'Débloquer avec Premium';

  @override
  String get collageEntitlementLoading => 'Vérification de l\'abonnement...';

  @override
  String get collageEntitlementError =>
      'Impossible de vérifier le statut de l\'abonnement pour le moment. Vos collages enregistrés restent en sécurité.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'L\'accès anticipé est verrouillé pour le moment. Vous pouvez toujours consulter, partager et enregistrer vos collages existants.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max photos';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Sélectionnez entre $min et $max photos pour ce modèle.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count photo(s) sélectionnée(s) ne rentrent pas dans ce modèle et restent conservées dans votre sélection.';
  }

  @override
  String get collageFromDeviceGallery => 'Galerie de l\'appareil';

  @override
  String get collageNoMemoryPhotos =>
      'Aucune photo de souvenir disponible pour le moment.';

  @override
  String get collageBrokenPhotoNotice =>
      'Certains fichiers photo ne sont plus disponibles sur cet appareil.';

  @override
  String get collageSlotTapHint =>
      'Appuyez sur un emplacement photo pour la remplacer ou la retirer.';

  @override
  String get collageMoveLeft => 'Déplacer avant';

  @override
  String get collageMoveRight => 'Déplacer après';

  @override
  String get collageOpen => 'Ouvrir';

  @override
  String get collageEdit => 'Modifier';

  @override
  String get collageConfirm => 'Confirmer';

  @override
  String get collageCancel => 'Annuler';

  @override
  String get collageTemplateClassicGrid => 'Grille classique';

  @override
  String get collageTemplateTwoPhoto => '2 photos';

  @override
  String get collageTemplateThreePhoto => '3 photos';

  @override
  String get collageTemplateFourPhotoGrid => 'Grille 4 photos';

  @override
  String get collageTemplateFivePhoto => '5 photos';

  @override
  String get collageTemplateSixPhoto => '6 photos';

  @override
  String get collageTemplateVerticalStory => 'Story verticale';

  @override
  String get collageTemplatePolaroid => 'Cadre instantané';

  @override
  String get collageTemplateMemoryBoard => 'Tableau souvenirs';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Créez des collages personnalisés à partir de vos photos.';

  @override
  String get profileCollageLaunchPending =>
      'La période d\'accès anticipé de 90 jours commencera à la date de sortie.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Gratuit pour tous dans ${days}j ${hours}h ${minutes}min';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE DÉBLOQUÉ DANS';

  @override
  String get collageCountdownDaysLabel => 'JOURS';

  @override
  String get collageCountdownHoursLabel => 'HEURES';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'Le compte à rebours public n\'a pas encore commencé. Il débutera lors de la sortie officielle ou dès maintenant avec Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Déblocage à votre heure locale : $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Exemples d\'aperçu';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Parcourez les 9 modèles avec des exemples avant de créer le vôtre.';

  @override
  String get collagePreviewModeBadge => 'Mode aperçu';

  @override
  String get collageAccessUnlockedTitle => 'Accès au Collage débloqué';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage est désormais gratuit pour tous. Les exports depuis un compte gratuit incluent la marque MEOWOIRS.';

  @override
  String get collageBrandingSettingTitle => 'Marque sur le collage';

  @override
  String get collageBrandingShow => 'Afficher la marque';

  @override
  String get collageBrandingHide => 'Masquer la marque';

  @override
  String get collageBrandingPremiumDesc =>
      'Choisissez si les collages exportés incluent le logo et le nom MEOWOIRS dans un coin aléatoire.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Les collages exportés depuis un compte gratuit incluent toujours la marque MEOWOIRS. Passez à Premium pour la masquer.';

  @override
  String get settingsCollageSectionTitle => 'Collage';

  @override
  String get collageUiCanvas => 'Toile';

  @override
  String get collageUiLayout => 'Mise en page';

  @override
  String get collageUiPhotos => 'Photos';

  @override
  String get collageUiText => 'Texte';

  @override
  String get collageUiStickers => 'Autocollants';

  @override
  String get collageUiBorder => 'Bordure';

  @override
  String get collageUiPreview => 'Aperçu';

  @override
  String get collageUiUndo => 'Annuler';

  @override
  String get collageUiRedo => 'Rétablir';

  @override
  String get collageUiSave => 'Enregistrer';

  @override
  String get collageUiExport => 'Exporter';

  @override
  String get collageUiDuplicate => 'Dupliquer';

  @override
  String get collageUiFront => 'Premier plan';

  @override
  String get collageUiForward => 'Avancer';

  @override
  String get collageUiBackward => 'Reculer';

  @override
  String get collageUiBack => 'Retour';

  @override
  String get collageUiDelete => 'Supprimer';

  @override
  String get collageUiBlendMode => 'Mode de fusion';

  @override
  String get collageUiAddPhotos => 'Ajouter des photos';

  @override
  String get collageUiMemories => 'Souvenirs';

  @override
  String get collageUiReplace => 'Remplacer';

  @override
  String get collageUiSwap => 'Permuter';

  @override
  String get collageUiRemove => 'Retirer';

  @override
  String get collageUiCover => 'Couvrir';

  @override
  String get collageUiContain => 'Contenir';

  @override
  String get collageUiFill => 'Remplir';

  @override
  String get collageUiZoom => 'Zoom';

  @override
  String get collageUiRotate => 'Rotation';

  @override
  String get collageUiCropTop => 'Rogner en haut';

  @override
  String get collageUiCropBottom => 'Rogner en bas';

  @override
  String get collageUiCropLeft => 'Rogner à gauche';

  @override
  String get collageUiCropRight => 'Rogner à droite';

  @override
  String get collageUiBrightness => 'Luminosité';

  @override
  String get collageUiContrast => 'Contraste';

  @override
  String get collageUiSaturation => 'Saturation';

  @override
  String get collageUiWarmth => 'Chaleur';

  @override
  String get collageUiVignette => 'Vignettage';

  @override
  String get collageUiAngle => 'Angle';

  @override
  String get collageUiAddText => 'Ajouter du texte';

  @override
  String get collageUiFont => 'Police';

  @override
  String get collageUiSize => 'Taille';

  @override
  String get collageUiBold => 'Gras';

  @override
  String get collageUiItalic => 'Italique';

  @override
  String get collageUiAlignLeft => 'Gauche';

  @override
  String get collageUiAlignCenter => 'Centrer';

  @override
  String get collageUiAlignRight => 'Droite';

  @override
  String get collageUiShadow => 'Ombre';

  @override
  String get collageUiOutline => 'Contour';

  @override
  String get collageUiOutlineColor => 'Couleur du contour';

  @override
  String get collageUiSolid => 'Uni';

  @override
  String get collageUiGradient => 'Dégradé';

  @override
  String get collageUiPattern => 'Motif';

  @override
  String get collageUiImage => 'Image';

  @override
  String get collageUiChooseBackgroundPhoto => 'Choisir une photo de fond';

  @override
  String get collageUiClearImage => 'Effacer l\'image';

  @override
  String get collageUiCanvasMargin => 'Marge de la toile';

  @override
  String get collageUiPhotoSpacing => 'Espacement des photos';

  @override
  String get collageUiPhotoBorder => 'Bordure de photo';

  @override
  String get collageUiPhotoBorderColor => 'Couleur de la bordure';

  @override
  String get collageUiCornerRadius => 'Rayon des coins';

  @override
  String get collageUiEmojiStickers => 'Autocollants emoji';

  @override
  String get collageUiShapes => 'Formes';

  @override
  String get collageUiShapeColor => 'Couleur de la forme';

  @override
  String get collageUiOverlayBlendMode => 'Mode de fusion';

  @override
  String get collageUiLayerOrder => 'Ordre des calques et actions';

  @override
  String get collageUiTextCardColors => 'Couleurs du texte et de la carte';

  @override
  String get collageUiTextContentLabel =>
      'Texte multilingue (Unicode pris en charge)';

  @override
  String get collageUiBackground => 'Fond';

  @override
  String get collageStudioTitle => 'Studio de Collage';

  @override
  String get collageStudioHeroTitle => 'Vos souvenirs, magnifiquement arrangés';

  @override
  String get collageStudioHeroSubtitle =>
      'Explorez des styles éditoriaux sélectionnés, puis appropriez-les-vous.';

  @override
  String get collageStudioCreate => 'Créer un collage';

  @override
  String get collageStudioExplore => 'Explorer les styles';

  @override
  String get collageStudioFeaturedTitle => 'Styles en vedette';

  @override
  String get collageStudioToolsTitle => 'Outils du studio';

  @override
  String get collageStudioCatAll => 'Tous';

  @override
  String get collageStudioCatEditorial => 'Éditorial';

  @override
  String get collageStudioCatLuxury => 'Luxe';

  @override
  String get collageStudioCatStory => 'Histoire';

  @override
  String get collageStudioCatFilm => 'Film';

  @override
  String get collageStudioCatMinimal => 'Minimaliste';

  @override
  String get collageStudioCatTravel => 'Voyage';

  @override
  String get collageStudioEditDesign => 'Modifier ce design';

  @override
  String get collageStudioDetailLayout => 'Mise en page';

  @override
  String get collageStudioDetailStyle => 'Style';

  @override
  String get collageStudioDetailAbout => 'À propos';

  @override
  String get collageStudioDetailTechniques => 'Techniques';

  @override
  String get collageStudioSampleNote =>
      'Les aperçus utilisent des photos d\'exemple intégrées — vos photos restent privées.';

  @override
  String get collageStudioGroupPhoto => 'Photo';

  @override
  String get collageStudioGroupText => 'Texte';

  @override
  String get collageStudioGroupLayers => 'Calques';

  @override
  String get collageStudioGroupBackground => 'Arrière-plan';

  @override
  String get collageStudioGroupCreative => 'Créatif';

  @override
  String get collageStudioGroupExport => 'Exporter';

  @override
  String get collageCountdownSecondsLabel => 'SECONDES';

  @override
  String get collageGalleryCountdownTitle => 'La grande révélation';

  @override
  String get collageGalleryFreeDesignBadge => 'GRATUIT';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 modèles sont gratuits à modifier pour toujours. Premium déverrouille toute la collection.';

  @override
  String get premiumUnlockDialogTitle => 'Libérez votre créativité';

  @override
  String get premiumUnlockDialogDescription =>
      'Déverrouillez tous les designs de collage et profitez de l\'expérience créative MEOWOIRS complète.';

  @override
  String get premiumUnlockFeatureTemplates =>
      'Tous les modèles de collage premium.';

  @override
  String get premiumUnlockFeatureLayouts =>
      'Mises en page créatives exclusives.';

  @override
  String get premiumUnlockFeatureAdFree => 'Expérience sans publicité.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Accès instantané aux nouvelles fonctionnalités.';

  @override
  String get premiumUnlockFeatureBranding => 'Contrôles de marque premium.';

  @override
  String get premiumUnlockExploreButton => 'Découvrir Premium';

  @override
  String get premiumUnlockLaterButton => 'Peut-être plus tard';

  @override
  String get premiumUnlockCountdownCaption =>
      'Ou attendez — tous les designs seront déverrouillés gratuitement dans :';

  @override
  String get premiumStorekitPreviewBadge =>
      'Aperçu StoreKit — les prix sont des valeurs de test du simulateur ; les achats sont désactivés dans cette version d\'aperçu.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Version d\'aperçu : les achats sont désactivés. L\'abonnement fonctionne dans la version App Store.';
}
