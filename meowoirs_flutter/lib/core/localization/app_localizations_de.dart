// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Jede Katze hat eine Geschichte';

  @override
  String get navHome => 'Start';

  @override
  String get navCats => 'Meine Katzen';

  @override
  String get navMemories => 'Erinnerungen';

  @override
  String get navProfile => 'Profil';

  @override
  String get navMyStory => 'Meine Geschichte';

  @override
  String get fabAddMemory => 'Erinnerung hinzufügen';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Du hast noch keine Erinnerungen...';

  @override
  String get homeEmptyDesc =>
      'Die kleinen Momente, die du mit deinen Katzen teilst, werden mit der Zeit zu deiner eigenen Geschichte.';

  @override
  String get homeEmptyAddMemory => 'Erste Erinnerung hinzufügen';

  @override
  String get homeEmptyAddCat => 'Erste Katze hinzufügen';

  @override
  String get homeCatsSectionTitle => 'Deine Katzen';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Katzengeschichten',
      one: '1 Katzengeschichte',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Letzte Erinnerungen';

  @override
  String get homeRecentMemoriesViewAll => 'Alle ansehen';

  @override
  String get homeCatsNoMemoriesTitle => 'Deine Katzen sind hier.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Halte die erste Erinnerung fest, die du mit ihnen teilst.';

  @override
  String get catsTitle => 'Meine Katzen';

  @override
  String get catsActionNewCat => 'Neue Katze';

  @override
  String get catsSubtitleDefault =>
      'Kleine Geschichten, die dein Leben berühren.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Sie berühren dein Leben: $summary';
  }

  @override
  String get catsFilterAll => 'Alle';

  @override
  String get catsFilterHome => 'Zuhause';

  @override
  String get catsFilterStreet => 'Draußen';

  @override
  String get catsEmptyTitle => 'Du hast noch keine Katze.';

  @override
  String get catsEmptyDesc =>
      'Beginne deine Geschichte, indem du eine Katze aus deinem Leben hinzufügst.';

  @override
  String get catsEmptyAddCat => 'Erste Katze hinzufügen';

  @override
  String get catsFilterEmptyHome =>
      'Du hast noch keine Wohnungskatze hinzugefügt.';

  @override
  String get catsFilterEmptyHomeCta => 'Wohnungskatze hinzufügen';

  @override
  String get catsFilterEmptyStreet =>
      'Du hast noch keine Straßenkatze hinzugefügt.';

  @override
  String get catsFilterEmptyStreetCta => 'Straßenkatze hinzufügen';

  @override
  String get catsFilterEmptyAll => 'Keine Katzen gefunden.';

  @override
  String get catsFilterEmptyAllCta => 'Katze hinzufügen';

  @override
  String get catTypeHome => 'Wohnungskatze';

  @override
  String get catTypeStreet => 'Straßenkatze';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen',
      one: '1 Erinnerung',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount Zuhause · $streetCount Draußen';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Katzen',
      one: '1 Katze',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Foto von $name';
  }

  @override
  String get addCatTitle => 'Katze hinzufügen';

  @override
  String get addCatSubtitle => 'Ihre Geschichte beginnt hier.';

  @override
  String get editCatTitle => 'Katze bearbeiten';

  @override
  String get editCatSubtitle => 'Details aktualisieren.';

  @override
  String get catNameLabel => 'Name der Katze';

  @override
  String get catNameHint => 'z. B. Minnoş';

  @override
  String get catNameRequired => 'Bitte geben Sie den Namen der Katze ein.';

  @override
  String get catNoteLabel => 'Persönliche Notiz';

  @override
  String get catNoteHint => 'Etwas über diese Katze...';

  @override
  String get catPhotoLabel => 'Foto';

  @override
  String get catTypeLabel => 'Katzentyp';

  @override
  String get catTypeHomeDesc => 'Dein Gefährte zu Hause';

  @override
  String get catTypeStreetDesc => 'Dein Freund von der Straße';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get changePhoto => 'Ändern';

  @override
  String get removePhoto => 'Entfernen';

  @override
  String get addPhotoSemantic => 'Katzenfoto hinzufügen';

  @override
  String get selectedPhotoSemantic => 'Ausgewähltes Katzenfoto';

  @override
  String get changePhotoSemantic => 'Foto ändern';

  @override
  String get removePhotoSemantic => 'Foto entfernen';

  @override
  String get memoriesTitle => 'Erinnerungen';

  @override
  String get memoriesSubtitle => 'Archiv der kleinen Momente deines Lebens.';

  @override
  String get memoriesFilterAll => 'Alle';

  @override
  String get memoriesEmptyTitle => 'Noch keine Erinnerungen.';

  @override
  String get memoriesEmptyDesc =>
      'Beginne damit, die kleinen Momente mit deinen Katzen festzuhalten.';

  @override
  String get memoriesGlobalEmptyTitle => 'Du hast noch keine Erinnerungen.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Kleine Momente mit deinen Katzen sammeln sich hier.';

  @override
  String get memoriesGlobalEmptyCta => 'Erste Erinnerung hinzufügen';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Noch keine Erinnerungen für $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Speichere eine kleine Erinnerung mit ihr.';

  @override
  String get memoriesFilterEmptyCta => 'Erinnerung hinzufügen';

  @override
  String get memoriesErrorTitle => 'Erinnerungen konnten nicht geladen werden';

  @override
  String get memoriesErrorDesc =>
      'Beim Laden der Erinnerungen ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get memoriesErrorRetry => 'Erneut versuchen';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Erinnerung mit $catName öffnen';
  }

  @override
  String get addMemoryTitle => 'Erinnerung hinzufügen';

  @override
  String get addMemorySubtitle => 'Halte einen kleinen Moment von heute fest.';

  @override
  String get editMemoryTitle => 'Erinnerung bearbeiten';

  @override
  String get editMemorySubtitle => 'Aktualisiere diese Erinnerung.';

  @override
  String get memoryNoteLabel => 'Notiz';

  @override
  String get memoryNoteHint => 'Was ist passiert?';

  @override
  String get memoryNoteHintLong =>
      'Was ist heute passiert? z. B. Ist heute wieder am Fenster eingeschlafen...';

  @override
  String get memoryWhoWith => 'Mit wem?';

  @override
  String get memoryPhotoSectionTitle =>
      'Ein Foto, das dich an diesen Moment erinnert';

  @override
  String get memoryWhatHappened => 'Was ist passiert?';

  @override
  String get memoryCatMoodSection => 'Ihre Stimmung';

  @override
  String get memoryUserMoodSection => 'Wie hast du dich gefühlt?';

  @override
  String get memoryWhenSection => 'Wann?';

  @override
  String get memorySaved => 'Gespeichert ✓';

  @override
  String get memorySelectCat => 'Katze auswählen';

  @override
  String get memoryCatRequired =>
      'Bitte wählen Sie eine Katze für diese Erinnerung aus.';

  @override
  String get memoryPhotoLabel => 'Foto';

  @override
  String get memoryCatMoodLabel => 'Stimmung der Katze';

  @override
  String get memoryUserMoodLabel => 'Deine Stimmung';

  @override
  String get memoryDateLabel => 'Datum';

  @override
  String get memoryTimeLabel => 'Uhrzeit';

  @override
  String get memoryDetailTitle => 'Erinnerungsdetails';

  @override
  String get memoryNotFoundTitle => 'Erinnerung nicht gefunden';

  @override
  String get memoryNotFoundDesc =>
      'Diese Erinnerung ist nicht mehr verfügbar oder wurde gelöscht.';

  @override
  String get memoryMoodSectionTitle => 'Stimmung';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Ihre Stimmung: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Deine Stimmung: $mood';
  }

  @override
  String get catDetailTitle => 'Katzengeschichte';

  @override
  String get catNotFoundTitle => 'Katze nicht gefunden';

  @override
  String get catNotFoundDesc =>
      'Diese Geschichte ist nicht mehr verfügbar oder wurde gelöscht.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Kleine Momente, die ihr geteilt habt. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Diese Geschichte beginnt mit ihrer ersten Erinnerung.';

  @override
  String get catDetailMemoryCountSingle => '1 kleiner Moment hier.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count kleine Momente hier.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Erinnerungen';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen gespeichert',
      one: '1 Erinnerung gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle =>
      'Die Geschichte beginnt gerade erst.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Hier kannst du den ersten kleinen Moment mit dieser Katze speichern.';

  @override
  String get catDetailEmptyMemoriesCta => 'Erste Erinnerung hinzufügen';

  @override
  String get catDetailActionAddMemory => 'Erinnerung hinzufügen';

  @override
  String get catDetailNoteTitle => 'Notiz';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Foto von $name';
  }

  @override
  String get catDetailBackSemantic => 'Zurück aus den Katzendetails';

  @override
  String get catDetailDeleteSemantic => 'Katze löschen';

  @override
  String get catDetailEditSemantic => 'Katze bearbeiten';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGreetingPrefix => 'Hallo';

  @override
  String get profileDefaultTitle => 'Deine Geschichte';

  @override
  String get profileSubtitle =>
      'Dies ist dein persönlicher Bereich in Meowoirs.';

  @override
  String get profileEditButton => 'Profil bearbeiten';

  @override
  String get profileEditDialogTitle => 'Profil bearbeiten';

  @override
  String get profileNicknameLabel => 'Spitzname';

  @override
  String get profileNicknameHint => 'z. B. Luna';

  @override
  String get profileSelectAvatar => 'Avatar auswählen';

  @override
  String get profileSave => 'Speichern';

  @override
  String get profileCancel => 'Abbrechen';

  @override
  String get favoriteCatTitle => 'Lieblingskatze';

  @override
  String get favoriteCatChange => 'Lieblingskatze ändern';

  @override
  String get favoriteCatSelect => 'Lieblingskatze auswählen';

  @override
  String get favoriteCatEmptyTitle => 'Du hast noch keine Lieblingskatze.';

  @override
  String get favoriteCatEmptyCta => 'Erste Katze hinzufügen';

  @override
  String get favoriteCatNoneSelected => 'Noch keine Lieblingskatze ausgewählt.';

  @override
  String get favoriteCatDialogTitle => 'Lieblingskatze auswählen';

  @override
  String get myStoryTitle => 'Meine Geschichte';

  @override
  String get myStorySubtitle =>
      'Kleine Momente zwischen dir und deinen Katzen.';

  @override
  String get myStoryViewAll => 'Ganze Geschichte ansehen';

  @override
  String get myStoryYourStory => 'Dein Meowoirs';

  @override
  String get myStoryCatsSection => 'Deine Katzen';

  @override
  String get myStorySeeAll => 'Alle ansehen';

  @override
  String get myStoryMostRememberedTitle => 'Am meisten erinnert';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen gespeichert',
      one: '1 Erinnerung gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Letzter Moment';

  @override
  String get myStoryBeginningTitle => 'Dein erster Moment in Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Deine Geschichte beginnt hier.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Die kleinen Momente mit deinen Katzen werden mit der Zeit zu deiner eigenen Geschichte.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Erste Erinnerung hinzufügen';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Erste Katze hinzufügen';

  @override
  String get myStoryPartialEmptyTitle =>
      'Noch keine Erinnerungen zum Erzählen.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Deine Katzen sind hier. Speichere den ersten kleinen Moment mit ihnen.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Erste Erinnerung hinzufügen';

  @override
  String get myStoryErrorTitle => 'Geschichte konnte nicht geladen werden';

  @override
  String get myStoryErrorDesc =>
      'Beim Laden Ihrer Geschichte ist ein Problem aufgetreten.';

  @override
  String get myStoryErrorRetry => 'Erneut versuchen';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, Katze mit den meisten Erinnerungen. $count Erinnerungen.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Dein erster Moment in Meowoirs: $date';
  }

  @override
  String get statCats => 'Katzen';

  @override
  String get statMemories => 'Momente';

  @override
  String get statHome => 'Zuhause';

  @override
  String get statStreet => 'Draußen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAppearance => 'Erscheinungsbild';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsPrivacyLegal => 'Datenschutz & Rechtliches';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsTermsOfService => 'Nutzungsbedingungen';

  @override
  String get settingsAdPrivacy => 'Werbe-Datenschutz';

  @override
  String get privacyPendingTitle => 'Information';

  @override
  String get privacyPendingDesc =>
      'Unsere Datenschutzerklärung und Nutzungsbedingungen sind bald online verfügbar.';

  @override
  String get umpNotRequired =>
      'Datenschutzoptionen sind für Ihre Region oder Sitzung nicht erforderlich.';

  @override
  String get umpPrivacySubtitle =>
      'Werbeeinstellungen und Berechtigungen verwalten';

  @override
  String get settingsLanguage => 'App-Sprache';

  @override
  String get settingsAppLanguage => 'App-Sprache';

  @override
  String get settingsReachUs => 'Kontakt aufnehmen';

  @override
  String get reachUsThankYouTitle => 'Vielen Dank, dass du Meowoirs nutzt.';

  @override
  String get reachUsThankYouDesc =>
      'Wir freuen uns, dass jede kleine Erinnerung mit dir zu einer Geschichte wird.';

  @override
  String get reachUsActionSuggestion => 'Vorschlag senden';

  @override
  String get reachUsActionBug => 'Fehler melden';

  @override
  String get reachUsActionContact => 'Schreib uns';

  @override
  String get reachUsNoEmailApp => 'Keine E-Mail-App auf diesem Gerät gefunden.';

  @override
  String get settingsApp => 'Anwendung';

  @override
  String versionFormat(String version) {
    return 'Version $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Version $version (Build $build)';
  }

  @override
  String get actionEdit => 'Bearbeiten';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionSave => 'Speichern';

  @override
  String get actionSaveChanges => 'Änderungen speichern';

  @override
  String get actionBack => 'Zurück';

  @override
  String get actionRetry => 'Wiederholen';

  @override
  String get loading => 'Wird geladen...';

  @override
  String get deleteCatTitle => 'Möchtest du diese Katze wirklich löschen?';

  @override
  String get deleteCatMessage =>
      'Das Katzenprofil wird gelöscht. Gespeicherte Erinnerungen bleiben erhalten.';

  @override
  String get deleteMemoryTitle =>
      'Möchtest du diese Erinnerung wirklich löschen?';

  @override
  String get deleteMemoryMessage => 'Diese Erinnerung wird dauerhaft gelöscht.';

  @override
  String get errorGenericOperation =>
      'Während des Vorgangs ist ein Fehler aufgetreten. Bitte versuche es erneut.';

  @override
  String get catSaveError =>
      'Beim Speichern der Katze ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get memorySaveError =>
      'Beim Speichern der Erinnerung ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get catDeleteError =>
      'Beim Löschen der Katze ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get memoryDeleteError =>
      'Beim Löschen der Erinnerung ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get photoLoadFailed => 'Foto konnte nicht geladen werden';

  @override
  String get legalViewOnline => 'Online ansehen';

  @override
  String get legalDocumentClose => 'Schließen';

  @override
  String get legalDataDeletion => 'Daten & Löschung';

  @override
  String get legalThirdParty => 'Drittanbieterdienste';

  @override
  String get legalAdvertisingConsent => 'Werbung & Einwilligung';

  @override
  String get legalDisclaimer => 'Rechtlicher Hinweis';

  @override
  String get legalDocumentLoadError => 'Dokument konnte nicht geladen werden.';

  @override
  String get legalDocumentRetry => 'Erneut versuchen';

  @override
  String get onboardingSkip => 'ÜBERSPRINGEN';

  @override
  String get onboardingContinue => 'Weiter →';

  @override
  String get onboardingStep1Chap => 'BAND I — KAPITEL 01';

  @override
  String get onboardingStep1Badge => 'MORGENLICHT';

  @override
  String get onboardingStep1Quote => '«Wie ein leises Flüstern...»';

  @override
  String get onboardingStep1Intro => 'EINFÜHRUNGSNOTIZ';

  @override
  String get onboardingStep1IntroSub => 'ERÖFFNUNG';

  @override
  String get onboardingStep1Title => 'Jede Katze hat eine Geschichte.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs ist Ihr persönlicher Raum, um die kleinen Momente, Fotos und Geschichten aufzubewahren, die Sie mit Ihren Katzen teilen.';

  @override
  String get onboardingStep1FeatureTitle =>
      'Erstellen Sie Ihr persönliches Archiv';

  @override
  String get onboardingStep1FeatureDesc =>
      'Bauen Sie Ihr eigenes Erinnerungsarchiv mit Fotos, Notizen und kleinen Momenten auf.';

  @override
  String get onboardingStep1Footer1 => 'MEOWOIRS ARCHIV';

  @override
  String get onboardingStep1Footer2 => 'ERSTE SEITE';

  @override
  String get onboardingStep2Chap => 'KAPITEL II — TAGEBUCHFRAGMENTE';

  @override
  String get onboardingStep2Title => 'Bewahren Sie die kleinen Momente.';

  @override
  String get onboardingStep2Subtitle =>
      'Ein Foto, ein paar Worte und das Gefühl dieses Moments.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Morgenschlaf';

  @override
  String get onboardingStep2Date => '14. Oktober';

  @override
  String get onboardingStep2Mood => 'Friedlich';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs verwandelt gewöhnliche Momente in kleine Geschichten, die Sie nicht vergessen wollen.';

  @override
  String get onboardingStep2Footer1 => 'PERSÖNLICHES ARCHIV';

  @override
  String get onboardingStep2Footer2 => 'KLEINE MOMENTE';

  @override
  String get onboardingStep3Chap => 'KAPITEL III — IN IHRER GESCHICHTE';

  @override
  String get onboardingStep3Title =>
      'Jede Katze kann in Ihrer Geschichte sein.';

  @override
  String get onboardingStep3Desc =>
      'Von der Katze in Ihrem Zuhause bis zu einem Freund, den Sie auf der Straße getroffen haben, bewahren Sie die kleinen Momente, die Ihr Leben berühren.';

  @override
  String get onboardingStep3HomeBadge => 'ZU HAUSE';

  @override
  String get onboardingStep3HomeTitle => 'Die Geschichte unseres Zuhauses';

  @override
  String get onboardingStep3StreetBadge => 'STRASSENGESCHICHTE';

  @override
  String get onboardingStep3StreetTitle => 'Geist der Straße';

  @override
  String get onboardingStep3StreetSubtitle =>
      'Olive — Alter Freund aus der Nachbarschaft';

  @override
  String get onboardingStep3FeatureTitle => 'Zu Hause oder auf der Straße';

  @override
  String get onboardingStep3FeatureDesc =>
      'Nehmen Sie die Katzen in Ihrem Zuhause oder die, die Sie auf der Straße treffen, in Ihre eigene Geschichte auf.';

  @override
  String get onboardingStep3Footer1 => 'MEOWOIRS ARCHIV';

  @override
  String get onboardingStep3Footer2 => 'JEDE KATZE';

  @override
  String get onboardingStep4Chap => 'KAPITEL IV • DATENSCHUTZ & VERTRAUEN';

  @override
  String get onboardingStep4Title => 'Ihre Geschichte gehört Ihnen.';

  @override
  String get onboardingStep4Desc =>
      'Ihre Erinnerungen und Fotos bleiben auf Ihrem Gerät. Meowoirs speichert sie nicht auf seinen Servern und erfordert kein Konto oder Cloud-Synchronisierung.';

  @override
  String get onboardingStep4FeatureTitle => 'Bleibt auf Ihrem Gerät';

  @override
  String get onboardingStep4FeatureDesc =>
      'Ihre Katzenprofile, Fotos, Notizen und Erinnerungen werden lokal auf Ihrem Gerät gespeichert.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Ich habe die Datenschutzrichtlinie gelesen und stimme zu.';

  @override
  String get onboardingStep4PrivacyLink => 'Datenschutzrichtlinie';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Ich habe die Nutzungsbedingungen gelesen und stimme zu.';

  @override
  String get onboardingStep4TermsLink => 'Nutzungsbedingungen';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Ich habe die Datenschutzrichtlinie und die Nutzungsbedingungen gelesen und stimme zu.';

  @override
  String get onboardingStep4Start => 'Meowoirs starten →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • PERSÖNLICHES ARCHIV';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Warme orange Katze';

  @override
  String get avatarDescSageCat => 'Ruhige Salbeikatze';

  @override
  String get avatarDescLavenderCat => 'Verträumte Lavendelkatze';

  @override
  String get avatarDescCuriousCat => 'Neugierige Katze';

  @override
  String get avatarDescCozyCat => 'Gemütliche schlafende Katze';

  @override
  String get avatarDescGentlePaw => 'Sanfter Pfotenabdruck';

  @override
  String get avatarDescStarGazer => 'Katze unter Sternen';

  @override
  String get avatarDescBookCat => 'Bücherkatze';

  @override
  String get avatarDescSunlitCat => 'Sonnige Katze';

  @override
  String get avatarDescWhiskerHeart => 'Schnurrhaar-Herz';

  @override
  String get debugPanelUnlocked => 'Entwickler-Panel freigeschaltet';

  @override
  String get debugOnboardingCompleted => 'Onboarding abgeschlossen';

  @override
  String get debugAcceptedLegalVersion => 'Akzeptierte rechtliche Version';

  @override
  String get debugResetOnboarding => 'ENTWICKLER: ONBOARDING ZURÜCKSETZEN';

  @override
  String get debugOnboardingResetToast => 'Onboarding-Status zurückgesetzt';

  @override
  String get profileNicknamePlaceholder => 'z.B. Luna';

  @override
  String get favoriteCatSectionTitle => 'Lieblingskatze';

  @override
  String get favoriteCatChangeButton => 'Lieblingskatze ändern';

  @override
  String get favoriteCatSelectButton => 'Lieblingskatze wählen';

  @override
  String get myStorySectionTitle => 'Meine Geschichte';

  @override
  String get profileSettingsButton => 'Einstellungen';

  @override
  String get tooltipBack => 'Zurück';

  @override
  String get semanticsSelected => 'ausgewählt';

  @override
  String get semanticsNotSelected => 'nicht ausgewählt';

  @override
  String get moodHappy => 'Glücklich';

  @override
  String get moodCurious => 'Neugierig';

  @override
  String get moodSleepy => 'Schläfrig';

  @override
  String get moodPlayful => 'Verspielt';

  @override
  String get moodCalm => 'Ruhig';

  @override
  String get moodAffectionate => 'Liebevoll';

  @override
  String get moodPeaceful => 'Friedlich';

  @override
  String get moodNostalgic => 'Sehnsuchtsvoll';

  @override
  String get moodJoyful => 'Fröhlich';

  @override
  String get moodEmotional => 'Emotional';

  @override
  String addMemorySelectDate(String date) {
    return 'Datum wählen: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Katze hinzufügen';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Erinnerung von $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Die kleinen Momente, die du mit deinen Katzen teilst, werden mit der Zeit zu deiner eigenen Geschichte.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Deine Katzen sind hier. Halte den ersten kleinen Moment fest, den du mit ihnen teilst.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sind hier $count kleine Momente',
      one: 'ist hier 1 kleiner Moment',
    );
    return 'Von $catName $_temp0 aufbewahrt.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Du hast $memoriesCount kleine Momente mit $catsCount Freunden gesammelt. Warme Momente zu Hause und kleine Straßengeschichten zusammen.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Du hast $memoriesCount kleine Momente mit $catsCount Katzen gesammelt. Mit der Zeit formen diese Momente deine Meowoirs-Geschichte.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get legalTitleTermsOfService => 'Nutzungsbedingungen';

  @override
  String get legalTitleDataDeletion => 'Richtlinie zur Datenlöschung';

  @override
  String get legalTitleThirdPartyServices => 'Drittanbieterdienste';

  @override
  String get legalTitleAdvertisingAndConsent =>
      'Werbung & Einwilligungsrichtlinie';

  @override
  String get legalTitleLegalDisclaimer => 'Rechtlicher Hinweis';

  @override
  String get memoriesViewMenuLabel => 'Ansicht';

  @override
  String get memoriesViewMenuSemantic => 'Ansichtsoptionen';

  @override
  String get memoriesViewModeTiles => 'Kacheln';

  @override
  String get memoriesViewModeLargeIcons => 'Große Symbole';

  @override
  String get memoriesViewModeSmallIcons => 'Kleine Symbole';

  @override
  String get memoriesViewModeList => 'Liste';

  @override
  String get memoriesViewModeContent => 'Inhalt';

  @override
  String get profileTryOtherAppsTitle => 'Unsere anderen Apps testen';

  @override
  String get profileTryOtherAppsSubtitle => 'Entdecke weitere Apps von LIMANEX';

  @override
  String get profileComingSoonTitle => 'Demnächst';

  @override
  String get profileComingSoonSubtitle => 'Kommende Funktionen ansehen';

  @override
  String get limanexAppsPageTitle => 'Unsere anderen Apps testen';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Mit Sorgfalt von LIMANEX entwickelt. Entdecke weitere durchdachte Apps unseres Studios.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organisiere medizinische Dokumente, verwalte Termine und tägliche Medikamentenerinnerungen privat auf deinem Gerät.';

  @override
  String get vitaCaseCtaExplore => 'VitaCase entdecken';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Der Store-Link konnte auf diesem Gerät nicht geöffnet werden.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'VitaCase-Vorschau';

  @override
  String get comingSoonPageTitle => 'Demnächst';

  @override
  String get comingSoonHeaderIntro =>
      'Spannende neue Funktionen sind unterwegs, um Meowoirs noch besonderer zu machen!';

  @override
  String get comingSoonFeature1Title => 'Erinnerungscollage';

  @override
  String get comingSoonFeature1Desc =>
      'Erstelle, bearbeite, speichere und exportiere wunderschöne Erinnerungscollagen mit 2–6 Fotos und drei Vorlagen, optional mit Titel, Datum und Katzenzuordnung.';

  @override
  String get comingSoonFeature2Title => 'Katzen-Chronik';

  @override
  String get comingSoonFeature2Desc =>
      'Führe die Erinnerungen einer Katze chronologisch zusammen – mit Datumsnavigation, ersten Begegnungen und besonderen Momenten.';

  @override
  String get comingSoonFeature3Title => 'An diesem Tag';

  @override
  String get comingSoonFeature3Desc =>
      'Entdecke Erinnerungen wieder, die in früheren Jahren am selben Datum gespeichert wurden, und hole besondere Momente zurück.';

  @override
  String get comingSoonFeature4Title => 'Unsere Geschichte';

  @override
  String get comingSoonFeature4Desc =>
      'Eine persönliche Geschichtsseite mit dem Kennenlerndatum, wichtigen Meilensteinen, ausgewählten Fotos und besonderen Erinnerungen.';

  @override
  String get comingSoonFeature5Title => 'Erinnerungsmeldungen';

  @override
  String get comingSoonFeature5Desc =>
      'Optionale lokale Erinnerungen, individuelle Einstellungen und dezente Benachrichtigungen, um bedeutsame Momente erneut zu erleben.';

  @override
  String get comingSoonFeature6Title => 'Archiv-Verbesserungen';

  @override
  String get comingSoonFeature6Desc =>
      'Verbesserte Suche, Datums- und Katzenfilter, Favoriten und schnellere Navigation im Erinnerungsarchiv.';

  @override
  String get comingSoonFeature7Title => 'Teilbare Erinnerungsdesigns';

  @override
  String get comingSoonFeature7Desc =>
      'Mehr Collagen-Layouts, zusätzliche visuelle Themen und Story-Exportformate zum Teilen ausgewählter Erinnerungen.';

  @override
  String get comingSoonFeature8Title => 'Persönliche Archiv-Werkzeuge';

  @override
  String get comingSoonFeature8Desc =>
      'Optionen zum lokalen Exportieren und Wiederherstellen des Archivs, verbesserte Dateiintegrität, Speicherverwaltung und Schutz vor Datenverlust.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Ich habe die Datenschutzrichtlinie gelesen und stimme ihr zu.';

  @override
  String get legalConsentExitApp => 'App beenden';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Rechtliche Version $version · Gültig ab $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Wir haben unsere Datenschutzrichtlinie und Nutzungsbedingungen aktualisiert. Bitte prüfen und akzeptieren Sie die aktualisierten Dokumente, um Meowoirs weiter zu nutzen.';

  @override
  String get legalConsentGateTitle =>
      'Aktualisierte Datenschutzrichtlinie & Nutzungsbedingungen';

  @override
  String get legalConsentReadDocumentHint => 'Zum Lesen tippen';

  @override
  String get legalConsentDeclinedNotice =>
      'Um Meowoirs zu nutzen, müssen beide Dokumente akzeptiert werden.';

  @override
  String get legalConsentReviewSectionTitle => 'Aktualisierte Dokumente prüfen';

  @override
  String get legalConsentAcceptContinue => 'Akzeptieren & Fortfahren';

  @override
  String get legalConsentTermsCheckbox =>
      'Ich habe die Nutzungsbedingungen gelesen und stimme ihnen zu.';

  @override
  String get legalTitleKvkkNotice => 'KVKK-Datenschutzhinweis (Türkisch)';

  @override
  String get legalTitleGdprNotice => 'DSGVO-Datenschutzhinweis (EU / EWR / UK)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Rechtliche Version $version · Inkrafttreten: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Zurück zu Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Danke für deine Unterstützung. Deine Premium-Vorteile sind auf diesem Gerät freigeschaltet.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium ist aktiv';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Nutze Meowoirs ohne Banner- oder Interstitial-Werbung, solange dein Abo aktiv ist.';

  @override
  String get premiumBenefitAdFreeTitle => 'Werbefreies Erlebnis';

  @override
  String get premiumBenefitCollageDesc =>
      'Erhalte direkten Zugriff, sobald die kommende Erinnerungscollage in Meowoirs startet.';

  @override
  String get premiumBenefitCollageTitle => 'Erinnerungscollage (Demnächst)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Erhalte sofortigen Zugriff auf aktuelle und kommende Premium-Funktionen bei Veröffentlichung.';

  @override
  String get premiumBenefitImmediateTitle => 'Sofortiger Premium-Zugang';

  @override
  String get premiumBenefitsTitle => 'Was Premium freischaltet';

  @override
  String get premiumBillingMonthly => 'Monatliche Abrechnung';

  @override
  String get premiumBillingSixMonths => 'Abrechnung alle 6 Monate';

  @override
  String get premiumBillingThreeMonths => 'Abrechnung alle 3 Monate';

  @override
  String get premiumChoosePlanTitle => 'Plan wählen';

  @override
  String premiumCtaStartTrial(int days) {
    return '$days Tage kostenlos testen';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Weiter • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Abonnieren';

  @override
  String get premiumEntrySubtitle =>
      'Werbefreiheit & kommende Premium-Funktionen';

  @override
  String get premiumHeroPill =>
      'Jede Katze verdient einen ruhigen Zufluchtsort';

  @override
  String get premiumHeroSubtitle =>
      'Unterstütze Meowoirs für ein werbefreies Tagebuch und sofortigen Zugriff auf Premium-Funktionen.';

  @override
  String get premiumHeroTitle => 'Bewahre deine Geschichten ohne Unterbrechung';

  @override
  String get premiumManageSubscription => 'Abo verwalten';

  @override
  String get premiumOfferingsLoading =>
      'Abo-Pläne werden aus dem Store geladen...';

  @override
  String get premiumOfferingsUnavailable =>
      'Abo-Pläne des Stores sind auf diesem Gerät derzeit nicht verfügbar.';

  @override
  String get premiumPlanMonthly => 'Monatlich';

  @override
  String get premiumPlanSixMonths => '6 Monate';

  @override
  String get premiumPlanThreeMonths => '3 Monate';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Du besitzt bereits ein aktives Abonnement. Dein Status wurde aktualisiert.';

  @override
  String get premiumPurchaseCancelled =>
      'Kauf abgebrochen. Es wurde nichts berechnet.';

  @override
  String get premiumPurchaseFailed =>
      'Der Kauf konnte derzeit nicht abgeschlossen werden. Bitte versuche es erneut.';

  @override
  String get premiumPurchaseInProgress =>
      'Ein anderer Kauf- oder Wiederherstellungsvorgang läuft bereits.';

  @override
  String get premiumPurchaseNetworkError =>
      'Netzwerkfehler bei der Verbindung zum Store. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get premiumPurchasePending =>
      'Dein Kauf wartet auf Store-Bestätigung. Premium wird nach Abschluss automatisch aktiviert.';

  @override
  String get premiumPurchaseSuccess =>
      'Willkommen bei Meowoirs Premium! Dein Abonnement ist aktiv.';

  @override
  String get premiumRenewalNotice =>
      'Abonnements verlängern sich automatisch, sofern sie nicht vor der Verlängerung gemäß den Regeln Ihres App-Stores in den Kontoeinstellungen gekündigt werden.';

  @override
  String get premiumRestoreEmpty =>
      'Für dieses Store-Konto wurde kein aktives Premium-Abo gefunden.';

  @override
  String get premiumRestoreFailed =>
      'Käufe konnten derzeit nicht wiederhergestellt werden. Bitte versuche es erneut.';

  @override
  String get premiumRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get premiumRestoreSuccess =>
      'Dein Meowoirs Premium-Abonnement wurde wiederhergestellt.';

  @override
  String get premiumTransparencyNotice =>
      'Deine Katzen, Erinnerungen, Notizen und Fotos bleiben lokal auf deinem Gerät. Das Beenden eines Abos löscht niemals gespeicherte Inhalte.';

  @override
  String premiumTrialBadge(int days) {
    return '$days Tage gratis testen';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Enthält $days Tage kostenlose Testphase für berechtigte Nutzer, danach $price pro Abrechnungszeitraum.';
  }

  @override
  String get premiumActiveThanks =>
      'Danke, dass du uns mit dem Meowoirs Support Pack unterstützt! ❤️';

  @override
  String get premiumActiveDescription =>
      'Danke, dass du uns hilfst, die Geschichten deiner Katzen zu bewahren. Deine Premium-Vorteile sind jetzt freigeschaltet.';

  @override
  String get premiumActiveBenefitsTitle => 'Deine Premium-Vorteile';

  @override
  String get premiumActiveBenefitAdFree => 'Werbefreies Erlebnis';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Sofortiger Zugriff auf Premium-Funktionen';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Zugriff auf neue Premium-Funktionen, sobald sie erscheinen';

  @override
  String get premiumMembershipTitle => 'Mitgliedschaftsdetails';

  @override
  String get premiumDetailPlan => 'Abo-Plan';

  @override
  String get premiumDetailStatus => 'Abo-Status';

  @override
  String get premiumDetailNextRenewal => 'Nächste Verlängerung';

  @override
  String get premiumDetailAccessUntil => 'Zugriff endet am';

  @override
  String get premiumDetailRenewalPrice => 'Verlängerungspreis';

  @override
  String get premiumStatusActiveRenewing =>
      'Aktiv · Verlängert sich automatisch';

  @override
  String get premiumStatusTrial =>
      'Kostenlose Testphase · Verlängert sich automatisch';

  @override
  String get premiumStatusCancelled => 'Gekündigt · Aktiv bis zum Enddatum';

  @override
  String get premiumStatusNonRenewing =>
      'Aktiv · Keine automatische Verlängerung';

  @override
  String get premiumStatusBillingIssue =>
      'Zahlungsproblem · Bitte Zahlungsmethode prüfen';

  @override
  String get premiumDetailsPartial =>
      'Einige Abo-Details sind gerade nicht im Store verfügbar. Tippe auf „Abo verwalten“ für aktuelle Informationen.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Dein Abo verlängert sich in jedem Abrechnungszeitraum automatisch, sofern es nicht gekündigt wird. Die Zahlung erfolgt über dein Google Play-Konto. Du kannst dein Abo jederzeit in deinen Google Play-Einstellungen verwalten oder kündigen.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return '$days Tage kostenlos testen: Während der Testphase fallen keine Kosten an. Die erste Zahlung ($price) wird am Ende der Testphase über dein Store-Konto abgerechnet. Danach verlängert sich das Abo $period für $price, sofern es nicht gekündigt wird.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'monatlich';

  @override
  String get premiumRenewalPeriodThreeMonths => 'alle 3 Monate';

  @override
  String get premiumRenewalPeriodSixMonths => 'alle 6 Monate';

  @override
  String get diagnosticsConsentCheckbox =>
      'Ich erlaube das Senden optionaler technischer Fehler- und Absturzberichte, um die Stabilität der App zu verbessern. Diese Einstellung ist optional und kann jederzeit geändert werden.';

  @override
  String get settingsDiagnosticsSectionTitle => 'Diagnose & Absturzberichte';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Optionale technische Fehler- und Absturzberichte';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Sendet nur technische Absturz- und Fehlerberichte zur Verbesserung der App-Stabilität; Ihre Katzen, Erinnerungen und Fotos werden niemals geteilt. Sie können dies jederzeit deaktivieren.';

  @override
  String get collageTitle => 'Collage';

  @override
  String get collageCreate => 'Collage erstellen';

  @override
  String get collageMyCollages => 'Meine Collagen';

  @override
  String get collageChooseTemplate => 'Vorlage wählen';

  @override
  String get collageChoosePhotos => 'Fotos auswählen';

  @override
  String get collageSelectFromMemories => 'Aus Erinnerungen wählen';

  @override
  String get collageSelectedPhotos => 'Ausgewählte Fotos';

  @override
  String get collageReplacePhoto => 'Foto ersetzen';

  @override
  String get collageRemovePhoto => 'Foto entfernen';

  @override
  String get collageReorderPhotos => 'Fotos neu anordnen';

  @override
  String get collagePreview => 'Vorschau';

  @override
  String get collageSave => 'Collage speichern';

  @override
  String get collageExportPng => 'PNG exportieren';

  @override
  String get collageShare => 'Collage teilen';

  @override
  String get collageSaveToGallery => 'In Galerie speichern';

  @override
  String get collageDelete => 'Collage löschen';

  @override
  String get collageEmptyArchive => 'Leeres Archiv';

  @override
  String get collagePremiumEarlyAccess => 'Premium-Vorabzugang';

  @override
  String get collageComingSoon => 'Demnächst';

  @override
  String get collagePermissionDenied => 'Berechtigung verweigert';

  @override
  String get collageExportFailed => 'Export fehlgeschlagen';

  @override
  String get collageSharingFailed => 'Teilen fehlgeschlagen';

  @override
  String get collageGallerySaveFailed => 'Speichern in Galerie fehlgeschlagen';

  @override
  String get collageRetry => 'Erneut versuchen';

  @override
  String get collageUnsavedChanges => 'Ungespeicherte Änderungen';

  @override
  String get collageDiscardChanges => 'Änderungen verwerfen';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Deine gespeicherten Katzen-Erinnerungscollagen erscheinen hier.';

  @override
  String get collageDeleteConfirmTitle => 'Collage löschen?';

  @override
  String get collageDeleteConfirmMessage =>
      'Dadurch wird die gespeicherte Collage aus Meowoirs entfernt. Deine Originalfotos in der Galerie und Katzenerinnerungen werden nicht gelöscht.';

  @override
  String get collageUnsavedChangesMessage =>
      'Du hast ungespeicherte Änderungen an der Collage. Verwerfen und verlassen?';

  @override
  String get collageKeepEditing => 'Weiter bearbeiten';

  @override
  String get collageSavedSuccess => 'Collage gespeichert';

  @override
  String get collageExportSuccess => 'PNG exportiert';

  @override
  String get collageGallerySaveSuccess => 'In Galerie gespeichert';

  @override
  String get collageShareSuccess => 'Bereit zum Teilen';

  @override
  String get collageComingSoonDescription =>
      'Die Erinnerungscollage kommt bald. Deine Katzenerinnerungen und Fotos bleiben sicher auf deinem Gerät.';

  @override
  String get collageEarlyAccessDescription =>
      'Schalte die Erinnerungscollage jetzt mit Meowoirs Premium frei oder warte auf den kostenlosen Zugang.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Kostenlos für alle in $days Tagen';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Kostenlos für alle in $hours Stunden';
  }

  @override
  String get collageUnlockWithPremium => 'Mit Premium freischalten';

  @override
  String get collageEntitlementLoading => 'Abonnementstatus wird geprüft...';

  @override
  String get collageEntitlementError =>
      'Abonnementstatus konnte derzeit nicht überprüft werden. Deine gespeicherten Collagen bleiben geschützt.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'Der Vorabzugang ist derzeit gesperrt. Du kannst deine bestehenden Collagen weiterhin ansehen, teilen und speichern.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max Fotos';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Wähle zwischen $min und $max Fotos für diese Vorlage.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count ausgewählte(s) Foto(s) passen nicht in diese Vorlage und bleiben in deiner Auswahl erhalten.';
  }

  @override
  String get collageFromDeviceGallery => 'Gerätegalerie';

  @override
  String get collageNoMemoryPhotos => 'Noch keine Erinnerungsfotos verfügbar.';

  @override
  String get collageBrokenPhotoNotice =>
      'Einige Fotodateien sind auf diesem Gerät nicht mehr verfügbar.';

  @override
  String get collageSlotTapHint =>
      'Tippe auf ein Fotofeld, um es zu ersetzen oder zu entfernen.';

  @override
  String get collageMoveLeft => 'Nach vorne verschieben';

  @override
  String get collageMoveRight => 'Nach hinten verschieben';

  @override
  String get collageOpen => 'Öffnen';

  @override
  String get collageEdit => 'Bearbeiten';

  @override
  String get collageConfirm => 'Bestätigen';

  @override
  String get collageCancel => 'Abbrechen';

  @override
  String get collageTemplateClassicGrid => 'Klassisches Raster';

  @override
  String get collageTemplateTwoPhoto => '2 Fotos';

  @override
  String get collageTemplateThreePhoto => '3 Fotos';

  @override
  String get collageTemplateFourPhotoGrid => '4er-Raster';

  @override
  String get collageTemplateFivePhoto => '5 Fotos';

  @override
  String get collageTemplateSixPhoto => '6 Fotos';

  @override
  String get collageTemplateVerticalStory => 'Vertikale Story';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Erinnerungstafel';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Erstelle eigene Collagen aus deinen Fotos.';

  @override
  String get profileCollageLaunchPending =>
      'Die 90-tägige Early-Access-Phase beginnt am Veröffentlichungsdatum.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Für alle kostenlos in ${days}T ${hours}Std ${minutes}Min';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE WIRD FREIGESCHALTET IN';

  @override
  String get collageCountdownDaysLabel => 'TAGE';

  @override
  String get collageCountdownHoursLabel => 'STD';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'Der öffentliche Countdown hat noch nicht begonnen. Er startet mit der offiziellen Veröffentlichung oder schaltet sofort mit Premium frei.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Freischaltung in deiner Ortszeit: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Vorschaubeispiele';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Sieh dir alle 9 Vorlagen mit Beispiel-Layouts an, bevor du eigene Collagen erstellst.';

  @override
  String get collagePreviewModeBadge => 'Vorschaumodus';

  @override
  String get collageAccessUnlockedTitle => 'Collagen-Zugang freigeschaltet';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage ist jetzt für alle kostenlos. Exporte aus kostenlosen Konten enthalten das MEOWOIRS-Branding.';

  @override
  String get collageBrandingSettingTitle => 'Branding auf Collage';

  @override
  String get collageBrandingShow => 'Branding anzeigen';

  @override
  String get collageBrandingHide => 'Branding ausblenden';

  @override
  String get collageBrandingPremiumDesc =>
      'Wähle, ob exportierte Collagen das MEOWOIRS-Logo und den Namen in einer zufälligen Ecke enthalten.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Exporte aus kostenlosen Konten enthalten immer das MEOWOIRS-Branding. Upgrade auf Premium, um es auszublenden.';

  @override
  String get settingsCollageSectionTitle => 'Collage';

  @override
  String get collageUiCanvas => 'Leinwand';

  @override
  String get collageUiLayout => 'Layout';

  @override
  String get collageUiPhotos => 'Fotos';

  @override
  String get collageUiText => 'Text';

  @override
  String get collageUiStickers => 'Sticker';

  @override
  String get collageUiBorder => 'Rahmen';

  @override
  String get collageUiPreview => 'Vorschau';

  @override
  String get collageUiUndo => 'Rückgängig';

  @override
  String get collageUiRedo => 'Wiederholen';

  @override
  String get collageUiSave => 'Speichern';

  @override
  String get collageUiExport => 'Exportieren';

  @override
  String get collageUiDuplicate => 'Duplizieren';

  @override
  String get collageUiFront => 'Nach vorn';

  @override
  String get collageUiForward => 'Vorwärts';

  @override
  String get collageUiBackward => 'Rückwärts';

  @override
  String get collageUiBack => 'Zurück';

  @override
  String get collageUiDelete => 'Löschen';

  @override
  String get collageUiBlendMode => 'Mischmodus';

  @override
  String get collageUiAddPhotos => 'Fotos hinzufügen';

  @override
  String get collageUiMemories => 'Erinnerungen';

  @override
  String get collageUiReplace => 'Ersetzen';

  @override
  String get collageUiSwap => 'Tauschen';

  @override
  String get collageUiRemove => 'Entfernen';

  @override
  String get collageUiCover => 'Ausfüllen';

  @override
  String get collageUiContain => 'Einpassen';

  @override
  String get collageUiFill => 'Füllen';

  @override
  String get collageUiZoom => 'Zoom';

  @override
  String get collageUiRotate => 'Drehen';

  @override
  String get collageUiCropTop => 'Oben zuschneiden';

  @override
  String get collageUiCropBottom => 'Unten zuschneiden';

  @override
  String get collageUiCropLeft => 'Links zuschneiden';

  @override
  String get collageUiCropRight => 'Rechts zuschneiden';

  @override
  String get collageUiBrightness => 'Helligkeit';

  @override
  String get collageUiContrast => 'Kontrast';

  @override
  String get collageUiSaturation => 'Sättigung';

  @override
  String get collageUiWarmth => 'Wärme';

  @override
  String get collageUiVignette => 'Vignette';

  @override
  String get collageUiAngle => 'Winkel';

  @override
  String get collageUiAddText => 'Text hinzufügen';

  @override
  String get collageUiFont => 'Schriftart';

  @override
  String get collageUiSize => 'Größe';

  @override
  String get collageUiBold => 'Fett';

  @override
  String get collageUiItalic => 'Kursiv';

  @override
  String get collageUiAlignLeft => 'Links';

  @override
  String get collageUiAlignCenter => 'Zentriert';

  @override
  String get collageUiAlignRight => 'Rechts';

  @override
  String get collageUiShadow => 'Schatten';

  @override
  String get collageUiOutline => 'Kontur';

  @override
  String get collageUiOutlineColor => 'Konturfarbe';

  @override
  String get collageUiSolid => 'Unifarben';

  @override
  String get collageUiGradient => 'Verlauf';

  @override
  String get collageUiPattern => 'Muster';

  @override
  String get collageUiImage => 'Bild';

  @override
  String get collageUiChooseBackgroundPhoto => 'Hintergrundbild wählen';

  @override
  String get collageUiClearImage => 'Bild entfernen';

  @override
  String get collageUiCanvasMargin => 'Leinwandrand';

  @override
  String get collageUiPhotoSpacing => 'Fotoabstand';

  @override
  String get collageUiPhotoBorder => 'Fotorahmen';

  @override
  String get collageUiPhotoBorderColor => 'Rahmenfarbe';

  @override
  String get collageUiCornerRadius => 'Eckenradius';

  @override
  String get collageUiEmojiStickers => 'Emoji-Sticker';

  @override
  String get collageUiShapes => 'Formen';

  @override
  String get collageUiShapeColor => 'Formfarbe';

  @override
  String get collageUiOverlayBlendMode => 'Mischmodus';

  @override
  String get collageUiLayerOrder => 'Ebenenreihenfolge & Aktionen';

  @override
  String get collageUiTextCardColors => 'Text- und Kartenfarben';

  @override
  String get collageUiTextContentLabel =>
      'Mehrsprachiger Text (Unicode unterstützt)';

  @override
  String get collageUiBackground => 'Hintergrund';

  @override
  String get collageStudioTitle => 'Collage-Studio';

  @override
  String get collageStudioHeroTitle => 'Deine Erinnerungen, schön arrangiert';

  @override
  String get collageStudioHeroSubtitle =>
      'Kuratierte Editorial-Stile entdecken und zu deinen machen.';

  @override
  String get collageStudioCreate => 'Collage erstellen';

  @override
  String get collageStudioExplore => 'Stile entdecken';

  @override
  String get collageStudioFeaturedTitle => 'Ausgewählte Stile';

  @override
  String get collageStudioToolsTitle => 'Studio-Werkzeuge';

  @override
  String get collageStudioCatAll => 'Alle';

  @override
  String get collageStudioCatEditorial => 'Editorial';

  @override
  String get collageStudioCatLuxury => 'Luxus';

  @override
  String get collageStudioCatStory => 'Story';

  @override
  String get collageStudioCatFilm => 'Film';

  @override
  String get collageStudioCatMinimal => 'Minimal';

  @override
  String get collageStudioCatTravel => 'Reisen';

  @override
  String get collageStudioEditDesign => 'Dieses Design bearbeiten';

  @override
  String get collageStudioDetailLayout => 'Layout';

  @override
  String get collageStudioDetailStyle => 'Stil';

  @override
  String get collageStudioDetailAbout => 'Über';

  @override
  String get collageStudioDetailTechniques => 'Techniken';

  @override
  String get collageStudioSampleNote =>
      'Vorschauen verwenden mitgelieferte Beispielfotos — deine Fotos bleiben privat.';

  @override
  String get collageStudioGroupPhoto => 'Foto';

  @override
  String get collageStudioGroupText => 'Text';

  @override
  String get collageStudioGroupLayers => 'Ebenen';

  @override
  String get collageStudioGroupBackground => 'Hintergrund';

  @override
  String get collageStudioGroupCreative => 'Kreativ';

  @override
  String get collageStudioGroupExport => 'Exportieren';

  @override
  String get collageCountdownSecondsLabel => 'SEKUNDEN';

  @override
  String get collageGalleryCountdownTitle => 'Die große Enthüllung';

  @override
  String get collageGalleryFreeDesignBadge => 'GRATIS';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 Designs sind für immer kostenlos bearbeitbar. Premium schaltet die gesamte Sammlung frei.';

  @override
  String get premiumUnlockDialogTitle => 'Entfessle deine Kreativität';

  @override
  String get premiumUnlockDialogDescription =>
      'Schalte alle Collage-Designs frei und genieße das komplette MEOWOIRS-Kreativitätserlebnis.';

  @override
  String get premiumUnlockFeatureTemplates => 'Alle Premium-Collage-Vorlagen.';

  @override
  String get premiumUnlockFeatureLayouts => 'Exklusive kreative Layouts.';

  @override
  String get premiumUnlockFeatureAdFree => 'Werbefreies Erlebnis.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Sofortiger Zugang zu neuen Funktionen.';

  @override
  String get premiumUnlockFeatureBranding => 'Premium-Branding-Steuerung.';

  @override
  String get premiumUnlockExploreButton => 'Premium entdecken';

  @override
  String get premiumUnlockLaterButton => 'Vielleicht später';

  @override
  String get premiumUnlockCountdownCaption =>
      'Oder warte — alle Designs werden kostenlos freigeschaltet in:';

  @override
  String get premiumStorekitPreviewBadge =>
      'StoreKit-Vorschau — Preise sind Simulator-Testwerte; Käufe sind in diesem Preview-Build deaktiviert.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Preview-Build: Käufe sind deaktiviert. Abonnieren funktioniert in der App-Store-Version.';
}
