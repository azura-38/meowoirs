// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Ogni gatto ha una storia';

  @override
  String get navHome => 'Home';

  @override
  String get navCats => 'I miei gatti';

  @override
  String get navMemories => 'Ricordi';

  @override
  String get navProfile => 'Profilo';

  @override
  String get navMyStory => 'La mia storia';

  @override
  String get fabAddMemory => 'Aggiungi ricordo';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Non hai ancora ricordi...';

  @override
  String get homeEmptyDesc =>
      'I piccoli momenti condivisi con i tuoi gatti diventeranno col tempo la tua storia.';

  @override
  String get homeEmptyAddMemory => 'Aggiungi il tuo primo ricordo';

  @override
  String get homeEmptyAddCat => 'Aggiungi il tuo primo gatto';

  @override
  String get homeCatsSectionTitle => 'I tuoi gatti';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count storie feline',
      one: '1 storia felina',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Ricordi recenti';

  @override
  String get homeRecentMemoriesViewAll => 'Vedi tutto';

  @override
  String get homeCatsNoMemoriesTitle => 'I tuoi gatti sono qui.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Conserva il primo ricordo che condividi con loro.';

  @override
  String get catsTitle => 'I miei gatti';

  @override
  String get catsActionNewCat => 'Nuovo gatto';

  @override
  String get catsSubtitleDefault => 'Piccole storie che toccano la tua vita.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Nella tua vita: $summary';
  }

  @override
  String get catsFilterAll => 'Tutti';

  @override
  String get catsFilterHome => 'Casa';

  @override
  String get catsFilterStreet => 'Strada';

  @override
  String get catsEmptyTitle => 'Non hai ancora un gatto.';

  @override
  String get catsEmptyDesc =>
      'Inizia la tua storia aggiungendo un gatto della tua vita.';

  @override
  String get catsEmptyAddCat => 'Aggiungi il tuo primo gatto';

  @override
  String get catsFilterEmptyHome => 'Non hai ancora aggiunto un gatto di casa.';

  @override
  String get catsFilterEmptyHomeCta => 'Aggiungi gatto di casa';

  @override
  String get catsFilterEmptyStreet =>
      'Non hai ancora aggiunto un gatto di strada.';

  @override
  String get catsFilterEmptyStreetCta => 'Aggiungi gatto di strada';

  @override
  String get catsFilterEmptyAll => 'Nessun gatto trovato.';

  @override
  String get catsFilterEmptyAllCta => 'Aggiungi gatto';

  @override
  String get catTypeHome => 'Gatto di casa';

  @override
  String get catTypeStreet => 'Gatto di strada';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricordi',
      one: '1 ricordo',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount in casa · $streetCount di strada';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gatti',
      one: '1 gatto',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Foto di $name';
  }

  @override
  String get addCatTitle => 'Aggiungi gatto';

  @override
  String get addCatSubtitle => 'La sua storia inizia qui.';

  @override
  String get editCatTitle => 'Modifica gatto';

  @override
  String get editCatSubtitle => 'Aggiorna i dettagli.';

  @override
  String get catNameLabel => 'Nome del gatto';

  @override
  String get catNameHint => 'es. Minnoş';

  @override
  String get catNameRequired => 'Inserisci il nome del gatto.';

  @override
  String get catNoteLabel => 'Nota personale';

  @override
  String get catNoteHint => 'Qualcosa su questo gatto...';

  @override
  String get catPhotoLabel => 'Foto';

  @override
  String get catTypeLabel => 'Tipo di gatto';

  @override
  String get catTypeHomeDesc => 'Il tuo compagno a casa';

  @override
  String get catTypeStreetDesc => 'Il tuo amico di strada';

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get changePhoto => 'Cambia';

  @override
  String get removePhoto => 'Rimuovi';

  @override
  String get addPhotoSemantic => 'Aggiungi foto del gatto';

  @override
  String get selectedPhotoSemantic => 'Foto del gatto selezionata';

  @override
  String get changePhotoSemantic => 'Cambia foto';

  @override
  String get removePhotoSemantic => 'Rimuovi foto';

  @override
  String get memoriesTitle => 'Ricordi';

  @override
  String get memoriesSubtitle => 'Archivio dei piccoli momenti della tua vita.';

  @override
  String get memoriesFilterAll => 'Tutti';

  @override
  String get memoriesEmptyTitle => 'Ancora nessun ricordo.';

  @override
  String get memoriesEmptyDesc =>
      'Inizia a salvare i piccoli momenti che condividi con i tuoi gatti.';

  @override
  String get memoriesGlobalEmptyTitle => 'Non hai ancora ricordi.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'I piccoli momenti con i tuoi gatti si raccoglieranno qui.';

  @override
  String get memoriesGlobalEmptyCta => 'Aggiungi il tuo primo ricordo';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Ancora nessun ricordo per $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Salva un piccolo ricordo trascorso insieme.';

  @override
  String get memoriesFilterEmptyCta => 'Aggiungi ricordo';

  @override
  String get memoriesErrorTitle => 'Impossibile caricare i ricordi';

  @override
  String get memoriesErrorDesc =>
      'Si è verificato un errore durante il caricamento dei ricordi. Riprova.';

  @override
  String get memoriesErrorRetry => 'Riprova';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Apri il ricordo salvato con $catName';
  }

  @override
  String get addMemoryTitle => 'Aggiungi ricordo';

  @override
  String get addMemorySubtitle => 'Conserva un piccolo ricordo di oggi.';

  @override
  String get editMemoryTitle => 'Modifica ricordo';

  @override
  String get editMemorySubtitle => 'Aggiorna questo ricordo.';

  @override
  String get memoryNoteLabel => 'Nota';

  @override
  String get memoryNoteHint => 'Cos\'è successo?';

  @override
  String get memoryNoteHintLong =>
      'Cos\'è successo oggi? es. Oggi si è riaddormentato vicino alla finestra...';

  @override
  String get memoryWhoWith => 'Con chi?';

  @override
  String get memoryPhotoSectionTitle =>
      'Una foto che ti ricordi questo momento';

  @override
  String get memoryWhatHappened => 'Cos\'è successo?';

  @override
  String get memoryCatMoodSection => 'Il suo umore';

  @override
  String get memoryUserMoodSection => 'Come ti sei sentito?';

  @override
  String get memoryWhenSection => 'Quando?';

  @override
  String get memorySaved => 'Salvato ✓';

  @override
  String get memorySelectCat => 'Seleziona gatto';

  @override
  String get memoryCatRequired => 'Seleziona un gatto per questo ricordo.';

  @override
  String get memoryPhotoLabel => 'Foto';

  @override
  String get memoryCatMoodLabel => 'Umore del gatto';

  @override
  String get memoryUserMoodLabel => 'Il tuo umore';

  @override
  String get memoryDateLabel => 'Data';

  @override
  String get memoryTimeLabel => 'Ora';

  @override
  String get memoryDetailTitle => 'Dettaglio ricordo';

  @override
  String get memoryNotFoundTitle => 'Ricordo non trovato';

  @override
  String get memoryNotFoundDesc =>
      'Questo ricordo non è più disponibile o potrebbe essere stato eliminato.';

  @override
  String get memoryMoodSectionTitle => 'Umore';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Il suo umore: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Il tuo umore: $mood';
  }

  @override
  String get catDetailTitle => 'Storia del gatto';

  @override
  String get catNotFoundTitle => 'Gatto non trovato';

  @override
  String get catNotFoundDesc =>
      'Questa storia non è più disponibile o potrebbe essere stata eliminata.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Piccoli momenti condivisi insieme. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Questa storia inizierà con il suo primo ricordo.';

  @override
  String get catDetailMemoryCountSingle => '1 piccolo momento qui.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count piccoli momenti qui.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Ricordi';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricordi salvati',
      one: '1 ricordo salvato',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'La storia è appena iniziata.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Qui puoi salvare il primo piccolo momento condiviso con questo gatto.';

  @override
  String get catDetailEmptyMemoriesCta => 'Aggiungi primo ricordo';

  @override
  String get catDetailActionAddMemory => 'Aggiungi ricordo';

  @override
  String get catDetailNoteTitle => 'Nota';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Foto di $name';
  }

  @override
  String get catDetailBackSemantic => 'Torna dai dettagli del gatto';

  @override
  String get catDetailDeleteSemantic => 'Elimina gatto';

  @override
  String get catDetailEditSemantic => 'Modifica gatto';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get profileGreetingPrefix => 'Ciao';

  @override
  String get profileDefaultTitle => 'La tua storia';

  @override
  String get profileSubtitle => 'Questo è il tuo spazio personale in Meowoirs.';

  @override
  String get profileEditButton => 'Modifica profilo';

  @override
  String get profileEditDialogTitle => 'Modifica profilo';

  @override
  String get profileNicknameLabel => 'Soprannome';

  @override
  String get profileNicknameHint => 'es. Luna';

  @override
  String get profileSelectAvatar => 'Scegli avatar';

  @override
  String get profileSave => 'Salva';

  @override
  String get profileCancel => 'Annulla';

  @override
  String get favoriteCatTitle => 'Gatto preferito';

  @override
  String get favoriteCatChange => 'Cambia gatto preferito';

  @override
  String get favoriteCatSelect => 'Seleziona gatto preferito';

  @override
  String get favoriteCatEmptyTitle => 'Non hai ancora un gatto preferito.';

  @override
  String get favoriteCatEmptyCta => 'Aggiungi il tuo primo gatto';

  @override
  String get favoriteCatNoneSelected => 'Nessun gatto preferito selezionato.';

  @override
  String get favoriteCatDialogTitle => 'Seleziona il gatto preferito';

  @override
  String get myStoryTitle => 'La mia storia';

  @override
  String get myStorySubtitle =>
      'Piccoli momenti raccolti tra te e i tuoi gatti.';

  @override
  String get myStoryViewAll => 'Guarda tutta la storia';

  @override
  String get myStoryYourStory => 'Il tuo Meowoirs';

  @override
  String get myStoryCatsSection => 'I tuoi gatti';

  @override
  String get myStorySeeAll => 'Vedi tutto';

  @override
  String get myStoryMostRememberedTitle => 'Più ricordato';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricordi salvati',
      one: '1 ricordo salvato',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Momento recente';

  @override
  String get myStoryBeginningTitle => 'Il tuo primo momento in Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'La tua storia inizierà qui.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'I piccoli momenti condivisi con i tuoi gatti diventeranno col tempo la tua storia.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Aggiungi primo ricordo';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Aggiungi primo gatto';

  @override
  String get myStoryPartialEmptyTitle => 'Nessun ricordo da raccontare ancora.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'I tuoi gatti sono qui. Salva il primo piccolo momento condiviso con loro.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Aggiungi primo ricordo';

  @override
  String get myStoryErrorTitle => 'Impossibile caricare la tua storia';

  @override
  String get myStoryErrorDesc =>
      'Si è verificato un problema durante il caricamento della tua storia.';

  @override
  String get myStoryErrorRetry => 'Riprova';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, gatto più ricordato. $count ricordi.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Il tuo primo momento in Meowoirs: $date';
  }

  @override
  String get statCats => 'Gatti';

  @override
  String get statMemories => 'Ricordi';

  @override
  String get statHome => 'Casa';

  @override
  String get statStreet => 'Strada';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsPrivacyLegal => 'Privacy e note legali';

  @override
  String get settingsPrivacyPolicy => 'Informativa sulla Privacy';

  @override
  String get settingsTermsOfService => 'Termini di Servizio';

  @override
  String get settingsAdPrivacy => 'Privacy degli annunci';

  @override
  String get privacyPendingTitle => 'Informazioni';

  @override
  String get privacyPendingDesc =>
      'L\'informativa sulla privacy e i termini saranno presto disponibili online.';

  @override
  String get umpNotRequired =>
      'Le opzioni di consenso pubblicitario non sono richieste per la tua regione.';

  @override
  String get umpPrivacySubtitle =>
      'Gestisci le preferenze e i permessi pubblicitari';

  @override
  String get settingsLanguage => 'Lingua dell\'app';

  @override
  String get settingsAppLanguage => 'Lingua dell\'app';

  @override
  String get settingsReachUs => 'Contattaci';

  @override
  String get reachUsThankYouTitle => 'Grazie per aver scelto Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'Siamo felici che ogni piccolo ricordo diventi una storia con te.';

  @override
  String get reachUsActionSuggestion => 'Invia suggerimento';

  @override
  String get reachUsActionBug => 'Segnala un problema';

  @override
  String get reachUsActionContact => 'Scrivici';

  @override
  String get reachUsNoEmailApp =>
      'Nessuna app di posta trovata su questo dispositivo.';

  @override
  String get settingsApp => 'Applicazione';

  @override
  String versionFormat(String version) {
    return 'Versione $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Versione $version (Build $build)';
  }

  @override
  String get actionEdit => 'Modifica';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionSave => 'Salva';

  @override
  String get actionSaveChanges => 'Salva modifiche';

  @override
  String get actionBack => 'Indietro';

  @override
  String get actionRetry => 'Riprova';

  @override
  String get loading => 'Caricamento...';

  @override
  String get deleteCatTitle => 'Sei sicuro di voler eliminare questo gatto?';

  @override
  String get deleteCatMessage =>
      'Il profilo del gatto verrà eliminato. I ricordi salvati saranno conservati.';

  @override
  String get deleteMemoryTitle =>
      'Sei sicuro di voler eliminare questo ricordo?';

  @override
  String get deleteMemoryMessage =>
      'Questo ricordo verrà eliminato definitivamente.';

  @override
  String get errorGenericOperation =>
      'Si è verificato un errore durante l\'operazione. Riprova.';

  @override
  String get catSaveError =>
      'Si è verificato un errore durante il salvataggio del gatto. Riprova.';

  @override
  String get memorySaveError =>
      'Si è verificato un errore durante il salvataggio del ricordo. Riprova.';

  @override
  String get catDeleteError =>
      'Si è verificato un errore durante l\'eliminazione del gatto. Riprova.';

  @override
  String get memoryDeleteError =>
      'Si è verificato un errore durante l\'eliminazione del ricordo. Riprova.';

  @override
  String get photoLoadFailed => 'Impossibile caricare la foto';

  @override
  String get legalViewOnline => 'Visualizza online';

  @override
  String get legalDocumentClose => 'Chiudi';

  @override
  String get legalDataDeletion => 'Dati e cancellazione';

  @override
  String get legalThirdParty => 'Servizi di terze parti';

  @override
  String get legalAdvertisingConsent => 'Pubblicità e consenso';

  @override
  String get legalDisclaimer => 'Note legali';

  @override
  String get legalDocumentLoadError => 'Impossibile caricare il documento.';

  @override
  String get legalDocumentRetry => 'Riprova';

  @override
  String get onboardingSkip => 'SALTA';

  @override
  String get onboardingContinue => 'Continua →';

  @override
  String get onboardingStep1Chap => 'VOLUME I — CAPITOLO 01';

  @override
  String get onboardingStep1Badge => 'LUCE MATTUTINA';

  @override
  String get onboardingStep1Quote => '«Come un sussurro silenzioso...»';

  @override
  String get onboardingStep1Intro => 'NOTA INTRODUTTIVA';

  @override
  String get onboardingStep1IntroSub => 'APERTURA';

  @override
  String get onboardingStep1Title => 'Ogni gatto ha una storia.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs è il tuo spazio personale per conservare i piccoli momenti, le foto e le storie che condividi con i tuoi gatti.';

  @override
  String get onboardingStep1FeatureTitle => 'Crea il tuo archivio personale';

  @override
  String get onboardingStep1FeatureDesc =>
      'Costruisci il tuo archivio di ricordi con foto, appunti e piccoli momenti.';

  @override
  String get onboardingStep1Footer1 => 'ARCHIVIO MEOWOIRS';

  @override
  String get onboardingStep1Footer2 => 'PRIMA PAGINA';

  @override
  String get onboardingStep2Chap => 'CAPITOLO II — FRAMMENTI DI DIARIO';

  @override
  String get onboardingStep2Title => 'Conserva i piccoli momenti.';

  @override
  String get onboardingStep2Subtitle =>
      'Una foto, poche parole e il sentimento di quel momento.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Sonno mattutino';

  @override
  String get onboardingStep2Date => '14 Ottobre';

  @override
  String get onboardingStep2Mood => 'Pacifico';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs trasforma i momenti ordinari in piccole storie che non vorrai dimenticare.';

  @override
  String get onboardingStep2Footer1 => 'ARCHIVIO PERSONALE';

  @override
  String get onboardingStep2Footer2 => 'PICCOLI MOMENTI';

  @override
  String get onboardingStep3Chap => 'CAPITOLO III — NELLA TUA STORIA';

  @override
  String get onboardingStep3Title =>
      'Ogni gatto può far parte della tua storia.';

  @override
  String get onboardingStep3Desc =>
      'Dal gatto in casa tua a un amico incontrato per strada, conserva i piccoli momenti che toccano la tua vita.';

  @override
  String get onboardingStep3HomeBadge => 'A CASA';

  @override
  String get onboardingStep3HomeTitle => 'La storia della nostra casa';

  @override
  String get onboardingStep3StreetBadge => 'STORIA DI STRADA';

  @override
  String get onboardingStep3StreetTitle => 'Spirito della strada';

  @override
  String get onboardingStep3StreetSubtitle =>
      'Olive — Vecchio amico del quartiere';

  @override
  String get onboardingStep3FeatureTitle => 'A casa o per strada';

  @override
  String get onboardingStep3FeatureDesc =>
      'Includi i gatti della tua casa o quelli che incontri per strada nella tua storia.';

  @override
  String get onboardingStep3Footer1 => 'ARCHIVIO MEOWOIRS';

  @override
  String get onboardingStep3Footer2 => 'OGNI GATTO';

  @override
  String get onboardingStep4Chap => 'CAPITOLO IV • PRIVACY E FIDUCIA';

  @override
  String get onboardingStep4Title => 'La tua storia è tua.';

  @override
  String get onboardingStep4Desc =>
      'I tuoi ricordi e le tue foto rimangono sul tuo dispositivo. Meowoirs non li archivia sui propri server e non richiede un account o la sincronizzazione cloud.';

  @override
  String get onboardingStep4FeatureTitle => 'Rimane sul tuo dispositivo';

  @override
  String get onboardingStep4FeatureDesc =>
      'I tuoi profili dei gatti, le foto, gli appunti e i ricordi sono archiviati localmente sul tuo dispositivo.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Ho letto e accetto l\'Informativa sulla privacy.';

  @override
  String get onboardingStep4PrivacyLink => 'Informativa sulla privacy';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Ho letto e accetto i Termini di servizio.';

  @override
  String get onboardingStep4TermsLink => 'Termini di servizio';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Ho letto e accetto l\'Informativa sulla privacy e i Termini di servizio.';

  @override
  String get onboardingStep4Start => 'Avvia Meowoirs →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • ARCHIVIO PERSONALE';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Gatto arancione caldo';

  @override
  String get avatarDescSageCat => 'Gatto salvia tranquillo';

  @override
  String get avatarDescLavenderCat => 'Gatto lavanda sognatore';

  @override
  String get avatarDescCuriousCat => 'Gatto curioso';

  @override
  String get avatarDescCozyCat => 'Gatto addormentato sereno';

  @override
  String get avatarDescGentlePaw => 'Zampina gentile';

  @override
  String get avatarDescStarGazer => 'Gatto sotto le stelle';

  @override
  String get avatarDescBookCat => 'Gatto lettore';

  @override
  String get avatarDescSunlitCat => 'Gatto al sole';

  @override
  String get avatarDescWhiskerHeart => 'Cuore con baffi';

  @override
  String get debugPanelUnlocked => 'Pannello sviluppatore sbloccato';

  @override
  String get debugOnboardingCompleted => 'Benvenuto completato';

  @override
  String get debugAcceptedLegalVersion => 'Versione legale accettata';

  @override
  String get debugResetOnboarding => 'SVILUPPATORE: REIMPOSTA BENVENUTO';

  @override
  String get debugOnboardingResetToast => 'Stato di benvenuto reimpostato';

  @override
  String get profileNicknamePlaceholder => 'es: Luna';

  @override
  String get favoriteCatSectionTitle => 'Gatto preferito';

  @override
  String get favoriteCatChangeButton => 'Cambia gatto preferito';

  @override
  String get favoriteCatSelectButton => 'Scegli gatto preferito';

  @override
  String get myStorySectionTitle => 'La mia storia';

  @override
  String get profileSettingsButton => 'Impostazioni';

  @override
  String get tooltipBack => 'Indietro';

  @override
  String get semanticsSelected => 'selezionato';

  @override
  String get semanticsNotSelected => 'non selezionato';

  @override
  String get moodHappy => 'Felice';

  @override
  String get moodCurious => 'Curioso';

  @override
  String get moodSleepy => 'Assonnato';

  @override
  String get moodPlayful => 'Giocoso';

  @override
  String get moodCalm => 'Calmo';

  @override
  String get moodAffectionate => 'Affettuoso';

  @override
  String get moodPeaceful => 'Sereno';

  @override
  String get moodNostalgic => 'Nostalgico';

  @override
  String get moodJoyful => 'Gioioso';

  @override
  String get moodEmotional => 'Emozionato';

  @override
  String addMemorySelectDate(String date) {
    return 'Seleziona data: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Aggiungi gatto';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Ricordo di $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'I piccoli momenti condivisi con i tuoi gatti diventeranno col tempo la tua storia.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'I tuoi gatti sono qui. Conserva il primo piccolo momento che condividi con loro.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piccoli momenti conservati',
      one: '1 piccolo momento conservato',
    );
    return '$catName ha $_temp0 qui.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Hai raccolto $memoriesCount piccoli momenti con $catsCount amici. Caldi istanti a casa e piccole storie di strada insieme.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Hai raccolto $memoriesCount piccoli momenti con $catsCount gatti. Nel tempo, questi istanti formano la tua storia Meowoirs.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get legalTitleTermsOfService => 'Termini di servizio';

  @override
  String get legalTitleDataDeletion =>
      'Informativa sulla cancellazione dei dati';

  @override
  String get legalTitleThirdPartyServices => 'Servizi di terze parti';

  @override
  String get legalTitleAdvertisingAndConsent => 'Pubblicità e consenso';

  @override
  String get legalTitleLegalDisclaimer => 'Note legali';

  @override
  String get memoriesViewMenuLabel => 'Visualizzazione';

  @override
  String get memoriesViewMenuSemantic => 'Opzioni di visualizzazione';

  @override
  String get memoriesViewModeTiles => 'Riquadri';

  @override
  String get memoriesViewModeLargeIcons => 'Icone grandi';

  @override
  String get memoriesViewModeSmallIcons => 'Icone piccole';

  @override
  String get memoriesViewModeList => 'Elenco';

  @override
  String get memoriesViewModeContent => 'Contenuto';

  @override
  String get profileTryOtherAppsTitle => 'Prova le nostre altre app';

  @override
  String get profileTryOtherAppsSubtitle => 'Scopri altre app di LIMANEX';

  @override
  String get profileComingSoonTitle => 'Prossimamente';

  @override
  String get profileComingSoonSubtitle => 'Scopri le prossime funzionalità';

  @override
  String get limanexAppsPageTitle => 'Prova le nostre altre app';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Realizzato con cura da LIMANEX. Scopri le altre applicazioni create dal nostro studio.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organizza i tuoi documenti medici, monitora gli appuntamenti e gestisci i promemoria dei farmaci privatamente sul tuo dispositivo.';

  @override
  String get vitaCaseCtaExplore => 'Esplora VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Impossibile aprire il link dello store su questo dispositivo.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'Anteprima di VitaCase';

  @override
  String get comingSoonPageTitle => 'Prossimamente';

  @override
  String get comingSoonHeaderIntro =>
      'Nuove entusiasmanti funzionalità sono in arrivo per rendere Meowoirs ancora più speciale!';

  @override
  String get comingSoonFeature1Title => 'Collage dei ricordi';

  @override
  String get comingSoonFeature1Desc =>
      'Crea, modifica, salva, riapri, elimina ed esporta splendidi collage utilizzando 2–6 foto e tre modelli, con titolo, data e gatto associato.';

  @override
  String get comingSoonFeature2Title => 'Cronologia del gatto';

  @override
  String get comingSoonFeature2Desc =>
      'Raccogli i ricordi di un gatto in ordine cronologico, con navigazione per data, primi incontri e momenti importanti.';

  @override
  String get comingSoonFeature3Title => 'In questo giorno';

  @override
  String get comingSoonFeature3Desc =>
      'Riscopri i ricordi salvati nella stessa data negli anni precedenti, riportando alla luce vecchie foto e momenti significativi.';

  @override
  String get comingSoonFeature4Title => 'La nostra storia';

  @override
  String get comingSoonFeature4Desc =>
      'Una pagina personale con la data del primo incontro con il tuo gatto, traguardi importanti, foto selezionate e ricordi speciali.';

  @override
  String get comingSoonFeature5Title => 'Promemoria dei ricordi';

  @override
  String get comingSoonFeature5Desc =>
      'Promemoria locali facoltativi, preferenze personalizzate e notifiche discrete per rivivere i ricordi più cari.';

  @override
  String get comingSoonFeature6Title => 'Miglioramenti all\'archivio';

  @override
  String get comingSoonFeature6Desc =>
      'Ricerca dei ricordi migliorata, filtri per data e gatto, preferiti e navigazione più rapida nell\'archivio.';

  @override
  String get comingSoonFeature7Title => 'Design condivisibili';

  @override
  String get comingSoonFeature7Desc =>
      'Più layout per collage, nuovi temi visivi e formati di esportazione in stile storia per condividere i ricordi selezionati.';

  @override
  String get comingSoonFeature8Title => 'Strumenti di archivio personale';

  @override
  String get comingSoonFeature8Desc =>
      'Esplora opzioni di esportazione e ripristino locale, migliora l\'integrità dei file, la gestione dello spazio e la protezione dai dati persi.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Ho letto e accetto l\'Informativa sulla privacy.';

  @override
  String get legalConsentExitApp => 'Esci dall\'app';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Versione legale $version · In vigore dal $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Abbiamo aggiornato la nostra Informativa sulla privacy e i Termini di servizio. Esamina e accetta i documenti aggiornati per continuare a usare Meowoirs.';

  @override
  String get legalConsentGateTitle =>
      'Informativa sulla privacy e Termini aggiornati';

  @override
  String get legalConsentReadDocumentHint => 'Tocca per leggere';

  @override
  String get legalConsentDeclinedNotice =>
      'È necessario accettare entrambi i documenti per utilizzare Meowoirs.';

  @override
  String get legalConsentReviewSectionTitle => 'Esamina i documenti aggiornati';

  @override
  String get legalConsentAcceptContinue => 'Accetta e continua';

  @override
  String get legalConsentTermsCheckbox =>
      'Ho letto e accetto i Termini di servizio.';

  @override
  String get legalTitleKvkkNotice => 'Informativa privacy KVKK (Turco)';

  @override
  String get legalTitleGdprNotice =>
      'Informativa sulla privacy GDPR (UE / SEE / UK)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Versione legale $version · Data di entrata in vigore: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Torna a Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Grazie per il supporto. I tuoi vantaggi Premium sono attivi su questo dispositivo.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium è attivo';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Usa Meowoirs senza banner né annunci interstiziali finché l\'abbonamento è attivo.';

  @override
  String get premiumBenefitAdFreeTitle => 'Esperienza senza pubblicità';

  @override
  String get premiumBenefitCollageDesc =>
      'Ottieni accesso immediato al lancio della prossima funzione Collage dei ricordi.';

  @override
  String get premiumBenefitCollageTitle => 'Collage dei ricordi (In arrivo)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Sblocca subito le funzionalità Premium attuali e future non appena saranno disponibili.';

  @override
  String get premiumBenefitImmediateTitle => 'Accesso Premium immediato';

  @override
  String get premiumBenefitsTitle => 'Cosa include Premium';

  @override
  String get premiumBillingMonthly => 'Fatturazione mensile';

  @override
  String get premiumBillingSixMonths => 'Fatturazione ogni 6 mesi';

  @override
  String get premiumBillingThreeMonths => 'Fatturazione ogni 3 mesi';

  @override
  String get premiumChoosePlanTitle => 'Scegli il tuo piano';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Inizia $days giorni gratis';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Continua • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Abbonati';

  @override
  String get premiumEntrySubtitle =>
      'Senza pubblicità e funzioni Premium future';

  @override
  String get premiumHeroPill => 'Ogni gatto merita un rifugio tranquillo';

  @override
  String get premiumHeroSubtitle =>
      'Sostieni Meowoirs per un diario senza pubblicità e accesso immediato alle funzioni Premium.';

  @override
  String get premiumHeroTitle => 'Custodisci le tue storie senza interruzioni';

  @override
  String get premiumManageSubscription => 'Gestisci abbonamento';

  @override
  String get premiumOfferingsLoading => 'Caricamento dei piani dallo store...';

  @override
  String get premiumOfferingsUnavailable =>
      'I piani di abbonamento non sono al momento disponibili su questo dispositivo.';

  @override
  String get premiumPlanMonthly => 'Mensile';

  @override
  String get premiumPlanSixMonths => '6 mesi';

  @override
  String get premiumPlanThreeMonths => '3 mesi';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Hai già un abbonamento attivo. Lo stato è stato aggiornato.';

  @override
  String get premiumPurchaseCancelled =>
      'Acquisto annullato. Nessun addebito effettuato.';

  @override
  String get premiumPurchaseFailed =>
      'Impossibile completare l\'acquisto al momento. Riprova.';

  @override
  String get premiumPurchaseInProgress =>
      'Un\'altra operazione di acquisto o ripristino è già in corso.';

  @override
  String get premiumPurchaseNetworkError =>
      'Errore di rete durante il contatto con lo store. Controlla la connessione e riprova.';

  @override
  String get premiumPurchasePending =>
      'L\'acquisto è in attesa di conferma dallo store. Premium si attiverà automaticamente al completamento.';

  @override
  String get premiumPurchaseSuccess =>
      'Benvenuto in Meowoirs Premium! Il tuo abbonamento è attivo.';

  @override
  String get premiumRenewalNotice =>
      'Gli abbonamenti si rinnovano automaticamente salvo annullamento prima del rinnovo nelle impostazioni dell\'account dello store, secondo le relative regole.';

  @override
  String get premiumRestoreEmpty =>
      'Nessun abbonamento Premium attivo trovato per questo account.';

  @override
  String get premiumRestoreFailed =>
      'Impossibile ripristinare gli acquisti al momento. Riprova.';

  @override
  String get premiumRestorePurchases => 'Ripristina acquisti';

  @override
  String get premiumRestoreSuccess =>
      'Il tuo abbonamento Meowoirs Premium è stato ripristinato.';

  @override
  String get premiumTransparencyNotice =>
      'Gatti, ricordi, note e foto restano sempre in locale sul tuo dispositivo. Terminare l\'abbonamento non cancella mai i tuoi dati.';

  @override
  String premiumTrialBadge(int days) {
    return '$days giorni gratis';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Include $days giorni di prova gratuita se idoneo, poi $price per periodo salvo disdetta anticipata.';
  }

  @override
  String get premiumActiveThanks =>
      'Grazie per averci supportato con il Meowoirs Support Pack! ❤️';

  @override
  String get premiumActiveDescription =>
      'Grazie per aiutarci a custodire le storie dei tuoi gatti. I tuoi vantaggi Premium sono ora attivi.';

  @override
  String get premiumActiveBenefitsTitle => 'I tuoi vantaggi Premium';

  @override
  String get premiumActiveBenefitAdFree => 'Esperienza senza pubblicità';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Accesso immediato alle funzioni Premium';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Accesso alle nuove funzioni Premium appena vengono rilasciate';

  @override
  String get premiumMembershipTitle => 'Dettagli abbonamento';

  @override
  String get premiumDetailPlan => 'Piano di abbonamento';

  @override
  String get premiumDetailStatus => 'Stato dell\'abbonamento';

  @override
  String get premiumDetailNextRenewal => 'Prossimo rinnovo';

  @override
  String get premiumDetailAccessUntil => 'Accesso fino al';

  @override
  String get premiumDetailRenewalPrice => 'Prezzo di rinnovo';

  @override
  String get premiumStatusActiveRenewing => 'Attivo · Rinnovo automatico';

  @override
  String get premiumStatusTrial => 'Prova gratuita · Rinnovo automatico';

  @override
  String get premiumStatusCancelled =>
      'Annullato · Attivo fino alla data di scadenza';

  @override
  String get premiumStatusNonRenewing => 'Attivo · Senza rinnovo automatico';

  @override
  String get premiumStatusBillingIssue =>
      'Problema di pagamento · Controlla il metodo di pagamento';

  @override
  String get premiumDetailsPartial =>
      'Alcuni dettagli dell\'abbonamento non sono al momento disponibili. Tocca Gestisci abbonamento per le informazioni aggiornate.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'L\'abbonamento si rinnova automaticamente a ogni periodo di fatturazione, salvo annullamento. Il pagamento viene addebitato sul tuo account Google Play. Puoi gestire o annullare l\'abbonamento in qualsiasi momento dalle impostazioni di Google Play.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return 'Prova gratuita di $days giorni: nessun addebito durante la prova. Il primo pagamento ($price) viene addebitato sul tuo account dello store al termine della prova. Poi l\'abbonamento si rinnova $period a $price, salvo annullamento.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'ogni mese';

  @override
  String get premiumRenewalPeriodThreeMonths => 'ogni 3 mesi';

  @override
  String get premiumRenewalPeriodSixMonths => 'ogni 6 mesi';

  @override
  String get diagnosticsConsentCheckbox =>
      'Consento l\'invio facoltativo di report tecnici di errori e arresti anomali per contribuire a migliorare la stabilità dell\'app. Questa preferenza è facoltativa e può essere modificata in qualsiasi momento.';

  @override
  String get settingsDiagnosticsSectionTitle =>
      'Diagnostica e Report di Arresto Anomalo';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Report Tecnici Facoltativi di Errori e Arresti Anomali';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Invia solo report tecnici di arresti anomali ed errori per migliorare la stabilità dell\'app; i tuoi gatti, ricordi e foto non vengono mai condivisi. Puoi disattivarlo in qualsiasi momento.';

  @override
  String get collageTitle => 'Collage';

  @override
  String get collageCreate => 'Crea collage';

  @override
  String get collageMyCollages => 'I miei collage';

  @override
  String get collageChooseTemplate => 'Scegli modello';

  @override
  String get collageChoosePhotos => 'Scegli foto';

  @override
  String get collageSelectFromMemories => 'Seleziona dai ricordi';

  @override
  String get collageSelectedPhotos => 'Foto selezionate';

  @override
  String get collageReplacePhoto => 'Sostituisci foto';

  @override
  String get collageRemovePhoto => 'Rimuovi foto';

  @override
  String get collageReorderPhotos => 'Riordina foto';

  @override
  String get collagePreview => 'Anteprima';

  @override
  String get collageSave => 'Salva collage';

  @override
  String get collageExportPng => 'Esporta PNG';

  @override
  String get collageShare => 'Condividi collage';

  @override
  String get collageSaveToGallery => 'Salva nella galleria';

  @override
  String get collageDelete => 'Elimina collage';

  @override
  String get collageEmptyArchive => 'Archivio vuoto';

  @override
  String get collagePremiumEarlyAccess => 'Accesso anticipato Premium';

  @override
  String get collageComingSoon => 'Prossimamente';

  @override
  String get collagePermissionDenied => 'Autorizzazione negata';

  @override
  String get collageExportFailed => 'Esportazione non riuscita';

  @override
  String get collageSharingFailed => 'Condivisione non riuscita';

  @override
  String get collageGallerySaveFailed =>
      'Salvataggio nella galleria non riuscito';

  @override
  String get collageRetry => 'Riprova';

  @override
  String get collageUnsavedChanges => 'Modifiche non salvate';

  @override
  String get collageDiscardChanges => 'Scarta modifiche';

  @override
  String get collageEmptyArchiveSubtitle =>
      'I tuoi collage di ricordi salvati appariranno qui.';

  @override
  String get collageDeleteConfirmTitle => 'Eliminare il collage?';

  @override
  String get collageDeleteConfirmMessage =>
      'Questa operazione rimuove il collage salvato da Meowoirs. Le foto originali nella galleria e i ricordi non verranno eliminati.';

  @override
  String get collageUnsavedChangesMessage =>
      'Hai modifiche al collage non salvate. Scartarle e uscire?';

  @override
  String get collageKeepEditing => 'Continua a modificare';

  @override
  String get collageSavedSuccess => 'Collage salvato';

  @override
  String get collageExportSuccess => 'PNG esportato';

  @override
  String get collageGallerySaveSuccess => 'Salvato nella galleria';

  @override
  String get collageShareSuccess => 'Pronto per la condivisione';

  @override
  String get collageComingSoonDescription =>
      'Il collage dei ricordi arriverà presto. I tuoi ricordi e le tue foto restano al sicuro sul dispositivo.';

  @override
  String get collageEarlyAccessDescription =>
      'Sblocca subito il collage dei ricordi con Meowoirs Premium oppure attendi l\'accesso gratuito.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Gratuito per tutti tra $days giorni';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Gratuito per tutti tra $hours ore';
  }

  @override
  String get collageUnlockWithPremium => 'Sblocca con Premium';

  @override
  String get collageEntitlementLoading => 'Verifica stato abbonamento...';

  @override
  String get collageEntitlementError =>
      'Impossibile verificare lo stato dell\'abbonamento ora. I tuoi collage salvati restano al sicuro.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'L\'accesso anticipato è attualmente bloccato. Puoi comunque visualizzare, condividere e salvare i collage esistenti.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max foto';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Seleziona tra $min e $max foto per questo modello.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count foto selezionate non rientrano in questo modello e restano nella tua selezione.';
  }

  @override
  String get collageFromDeviceGallery => 'Galleria dispositivo';

  @override
  String get collageNoMemoryPhotos =>
      'Nessuna foto ricordo disponibile al momento.';

  @override
  String get collageBrokenPhotoNotice =>
      'Alcuni file foto non sono più disponibili su questo dispositivo.';

  @override
  String get collageSlotTapHint =>
      'Tocca uno slot foto per sostituirlo o rimuoverlo.';

  @override
  String get collageMoveLeft => 'Sposta prima';

  @override
  String get collageMoveRight => 'Sposta dopo';

  @override
  String get collageOpen => 'Apri';

  @override
  String get collageEdit => 'Modifica';

  @override
  String get collageConfirm => 'Conferma';

  @override
  String get collageCancel => 'Annulla';

  @override
  String get collageTemplateClassicGrid => 'Griglia classica';

  @override
  String get collageTemplateTwoPhoto => '2 foto';

  @override
  String get collageTemplateThreePhoto => '3 foto';

  @override
  String get collageTemplateFourPhotoGrid => 'Griglia 4 foto';

  @override
  String get collageTemplateFivePhoto => '5 foto';

  @override
  String get collageTemplateSixPhoto => '6 foto';

  @override
  String get collageTemplateVerticalStory => 'Storia verticale';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Bacheca ricordi';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Crea collage personalizzati con le tue foto.';

  @override
  String get profileCollageLaunchPending =>
      'Il periodo di accesso anticipato di 90 giorni inizierà alla data di rilascio.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Gratis per tutti tra ${days}g ${hours}h ${minutes}m';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE SI SBLOCCA TRA';

  @override
  String get collageCountdownDaysLabel => 'GIORNI';

  @override
  String get collageCountdownHoursLabel => 'ORE';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'Il conto alla rovescia pubblico non è ancora iniziato. Inizierà al rilascio ufficiale oppure sblocca subito con Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Sblocco nel tuo fuso orario: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Esempi di anteprima';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Esplora tutti i 9 modelli con layout di esempio prima di creare il tuo.';

  @override
  String get collagePreviewModeBadge => 'Modalità anteprima';

  @override
  String get collageAccessUnlockedTitle => 'Accesso a Collage sbloccato';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage è ora gratuito per tutti. Le immagini esportate dagli account gratuiti includono il marchio MEOWOIRS.';

  @override
  String get collageBrandingSettingTitle => 'Marchio sul collage';

  @override
  String get collageBrandingShow => 'Mostra marchio';

  @override
  String get collageBrandingHide => 'Nascondi marchio';

  @override
  String get collageBrandingPremiumDesc =>
      'Scegli se i collage esportati includono il logo e il nome MEOWOIRS in un angolo casuale.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'I collage esportati dagli account gratuiti includono sempre il marchio MEOWOIRS. Passa a Premium per nasconderlo.';

  @override
  String get settingsCollageSectionTitle => 'Collage';

  @override
  String get collageUiCanvas => 'Tela';

  @override
  String get collageUiLayout => 'Layout';

  @override
  String get collageUiPhotos => 'Foto';

  @override
  String get collageUiText => 'Testo';

  @override
  String get collageUiStickers => 'Sticker';

  @override
  String get collageUiBorder => 'Bordo';

  @override
  String get collageUiPreview => 'Anteprima';

  @override
  String get collageUiUndo => 'Annulla';

  @override
  String get collageUiRedo => 'Ripeti';

  @override
  String get collageUiSave => 'Salva';

  @override
  String get collageUiExport => 'Esporta';

  @override
  String get collageUiDuplicate => 'Duplica';

  @override
  String get collageUiFront => 'In primo piano';

  @override
  String get collageUiForward => 'Avanti';

  @override
  String get collageUiBackward => 'Indietro';

  @override
  String get collageUiBack => 'Indietro';

  @override
  String get collageUiDelete => 'Elimina';

  @override
  String get collageUiBlendMode => 'Modalità fusione';

  @override
  String get collageUiAddPhotos => 'Aggiungi foto';

  @override
  String get collageUiMemories => 'Ricordi';

  @override
  String get collageUiReplace => 'Sostituisci';

  @override
  String get collageUiSwap => 'Scambia';

  @override
  String get collageUiRemove => 'Rimuovi';

  @override
  String get collageUiCover => 'Copri';

  @override
  String get collageUiContain => 'Contieni';

  @override
  String get collageUiFill => 'Riempi';

  @override
  String get collageUiZoom => 'Zoom';

  @override
  String get collageUiRotate => 'Ruota';

  @override
  String get collageUiCropTop => 'Ritaglia in alto';

  @override
  String get collageUiCropBottom => 'Ritaglia in basso';

  @override
  String get collageUiCropLeft => 'Ritaglia a sinistra';

  @override
  String get collageUiCropRight => 'Ritaglia a destra';

  @override
  String get collageUiBrightness => 'Luminosità';

  @override
  String get collageUiContrast => 'Contrasto';

  @override
  String get collageUiSaturation => 'Saturazione';

  @override
  String get collageUiWarmth => 'Calore';

  @override
  String get collageUiVignette => 'Vignettatura';

  @override
  String get collageUiAngle => 'Angolo';

  @override
  String get collageUiAddText => 'Aggiungi testo';

  @override
  String get collageUiFont => 'Carattere';

  @override
  String get collageUiSize => 'Dimensione';

  @override
  String get collageUiBold => 'Grassetto';

  @override
  String get collageUiItalic => 'Corsivo';

  @override
  String get collageUiAlignLeft => 'Sinistra';

  @override
  String get collageUiAlignCenter => 'Centro';

  @override
  String get collageUiAlignRight => 'Destra';

  @override
  String get collageUiShadow => 'Ombra';

  @override
  String get collageUiOutline => 'Contorno';

  @override
  String get collageUiOutlineColor => 'Colore contorno';

  @override
  String get collageUiSolid => 'Tinta unita';

  @override
  String get collageUiGradient => 'Gradiente';

  @override
  String get collageUiPattern => 'Motivo';

  @override
  String get collageUiImage => 'Immagine';

  @override
  String get collageUiChooseBackgroundPhoto => 'Scegli foto di sfondo';

  @override
  String get collageUiClearImage => 'Rimuovi immagine';

  @override
  String get collageUiCanvasMargin => 'Margine tela';

  @override
  String get collageUiPhotoSpacing => 'Spaziatura foto';

  @override
  String get collageUiPhotoBorder => 'Bordo foto';

  @override
  String get collageUiPhotoBorderColor => 'Colore bordo';

  @override
  String get collageUiCornerRadius => 'Raggio angoli';

  @override
  String get collageUiEmojiStickers => 'Sticker emoji';

  @override
  String get collageUiShapes => 'Forme';

  @override
  String get collageUiShapeColor => 'Colore forma';

  @override
  String get collageUiOverlayBlendMode => 'Modalità fusione';

  @override
  String get collageUiLayerOrder => 'Ordine livelli e azioni';

  @override
  String get collageUiTextCardColors => 'Colori testo e scheda';

  @override
  String get collageUiTextContentLabel =>
      'Testo multilingue (Unicode supportato)';

  @override
  String get collageUiBackground => 'Sfondo';

  @override
  String get collageStudioTitle => 'Studio di Collage';

  @override
  String get collageStudioHeroTitle =>
      'I tuoi ricordi, splendidamente disposti';

  @override
  String get collageStudioHeroSubtitle =>
      'Esplora stili editoriali curati e rendili tuoi.';

  @override
  String get collageStudioCreate => 'Crea collage';

  @override
  String get collageStudioExplore => 'Esplora stili';

  @override
  String get collageStudioFeaturedTitle => 'Stili in evidenza';

  @override
  String get collageStudioToolsTitle => 'Strumenti dello studio';

  @override
  String get collageStudioCatAll => 'Tutti';

  @override
  String get collageStudioCatEditorial => 'Editoriale';

  @override
  String get collageStudioCatLuxury => 'Lusso';

  @override
  String get collageStudioCatStory => 'Storia';

  @override
  String get collageStudioCatFilm => 'Pellicola';

  @override
  String get collageStudioCatMinimal => 'Minimalista';

  @override
  String get collageStudioCatTravel => 'Viaggi';

  @override
  String get collageStudioEditDesign => 'Modifica questo design';

  @override
  String get collageStudioDetailLayout => 'Layout';

  @override
  String get collageStudioDetailStyle => 'Stile';

  @override
  String get collageStudioDetailAbout => 'Informazioni';

  @override
  String get collageStudioDetailTechniques => 'Tecniche';

  @override
  String get collageStudioSampleNote =>
      'Le anteprime usano foto campione incluse — le tue foto restano private.';

  @override
  String get collageStudioGroupPhoto => 'Foto';

  @override
  String get collageStudioGroupText => 'Testo';

  @override
  String get collageStudioGroupLayers => 'Livelli';

  @override
  String get collageStudioGroupBackground => 'Sfondo';

  @override
  String get collageStudioGroupCreative => 'Creativo';

  @override
  String get collageStudioGroupExport => 'Esporta';

  @override
  String get collageCountdownSecondsLabel => 'SECONDI';

  @override
  String get collageGalleryCountdownTitle => 'La grande rivelazione';

  @override
  String get collageGalleryFreeDesignBadge => 'GRATIS';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 design sono gratuiti da modificare per sempre. Premium sblocca l\'intera collezione.';

  @override
  String get premiumUnlockDialogTitle => 'Sblocca la tua creatività';

  @override
  String get premiumUnlockDialogDescription =>
      'Sblocca tutti i design collage e goditi l\'esperienza creativa MEOWOIRS completa.';

  @override
  String get premiumUnlockFeatureTemplates =>
      'Tutti i modelli collage premium.';

  @override
  String get premiumUnlockFeatureLayouts => 'Layout creativi esclusivi.';

  @override
  String get premiumUnlockFeatureAdFree => 'Esperienza senza pubblicità.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Accesso immediato alle nuove funzionalità.';

  @override
  String get premiumUnlockFeatureBranding => 'Controlli di branding premium.';

  @override
  String get premiumUnlockExploreButton => 'Esplora Premium';

  @override
  String get premiumUnlockLaterButton => 'Forse più tardi';

  @override
  String get premiumUnlockCountdownCaption =>
      'Oppure aspetta — tutti i design si sbloccano gratuitamente tra:';

  @override
  String get premiumStorekitPreviewBadge =>
      'Anteprima StoreKit — i prezzi sono valori di test del simulatore; gli acquisti sono disattivati in questa build di anteprima.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Build di anteprima: gli acquisti sono disattivati. L\'abbonamento funziona nella versione dell\'App Store.';
}
