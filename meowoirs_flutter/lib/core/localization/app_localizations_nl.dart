// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Elke kat heeft een verhaal';

  @override
  String get navHome => 'Home';

  @override
  String get navCats => 'Mijn katten';

  @override
  String get navMemories => 'Herinneringen';

  @override
  String get navProfile => 'Profiel';

  @override
  String get navMyStory => 'Mijn verhaal';

  @override
  String get fabAddMemory => 'Herinnering toevoegen';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Je hebt nog geen herinneringen...';

  @override
  String get homeEmptyDesc =>
      'De kleine momenten die je met je katten deelt, worden vanzelf jouw eigen verhaal.';

  @override
  String get homeEmptyAddMemory => 'Voeg je eerste herinnering toe';

  @override
  String get homeEmptyAddCat => 'Voeg je eerste kat toe';

  @override
  String get homeCatsSectionTitle => 'Jouw katten';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kattenverhalen',
      one: '1 kattenverhaal',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Recente herinneringen';

  @override
  String get homeRecentMemoriesViewAll => 'Alles bekijken';

  @override
  String get homeCatsNoMemoriesTitle => 'Je katten zijn hier.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Bewaar de eerste herinnering die je met ze deelt.';

  @override
  String get catsTitle => 'Mijn katten';

  @override
  String get catsActionNewCat => 'Nieuwe kat';

  @override
  String get catsSubtitleDefault => 'Kleine verhalen die je leven raken.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'In je leven: $summary';
  }

  @override
  String get catsFilterAll => 'Alle';

  @override
  String get catsFilterHome => 'Thuis';

  @override
  String get catsFilterStreet => 'Straat';

  @override
  String get catsEmptyTitle => 'Je hebt nog geen kat.';

  @override
  String get catsEmptyDesc =>
      'Begin je verhaal door een kat uit je leven toe te voegen.';

  @override
  String get catsEmptyAddCat => 'Voeg je eerste kat toe';

  @override
  String get catsFilterEmptyHome => 'Je hebt nog geen huiskat toegevoegd.';

  @override
  String get catsFilterEmptyHomeCta => 'Huiskat toevoegen';

  @override
  String get catsFilterEmptyStreet => 'Je hebt nog geen straatkat toegevoegd.';

  @override
  String get catsFilterEmptyStreetCta => 'Straatkat toevoegen';

  @override
  String get catsFilterEmptyAll => 'Geen katten gevonden.';

  @override
  String get catsFilterEmptyAllCta => 'Kat toevoegen';

  @override
  String get catTypeHome => 'Huiskat';

  @override
  String get catTypeStreet => 'Straatkat';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herinneringen',
      one: '1 herinnering',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount thuis · $streetCount straat';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count katten',
      one: '1 kat',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Foto van $name';
  }

  @override
  String get addCatTitle => 'Kat toevoegen';

  @override
  String get addCatSubtitle => 'Zijn of haar verhaal begint hier.';

  @override
  String get editCatTitle => 'Kat bewerken';

  @override
  String get editCatSubtitle => 'Gegevens bijwerken.';

  @override
  String get catNameLabel => 'Naam van de kat';

  @override
  String get catNameHint => 'bijv. Minnoş';

  @override
  String get catNameRequired => 'Voer de naam van de kat in.';

  @override
  String get catNoteLabel => 'Persoonlijke notitie';

  @override
  String get catNoteHint => 'Iets over deze kat...';

  @override
  String get catPhotoLabel => 'Foto';

  @override
  String get catTypeLabel => 'Type kat';

  @override
  String get catTypeHomeDesc => 'Je maatje thuis';

  @override
  String get catTypeStreetDesc => 'Je vriend van de straat';

  @override
  String get addPhoto => 'Foto toevoegen';

  @override
  String get changePhoto => 'Wijzigen';

  @override
  String get removePhoto => 'Verwijderen';

  @override
  String get addPhotoSemantic => 'Kattenfoto toevoegen';

  @override
  String get selectedPhotoSemantic => 'Geselecteerde kattenfoto';

  @override
  String get changePhotoSemantic => 'Foto wijzigen';

  @override
  String get removePhotoSemantic => 'Foto verwijderen';

  @override
  String get memoriesTitle => 'Herinneringen';

  @override
  String get memoriesSubtitle => 'Archief van kleine momenten in je leven.';

  @override
  String get memoriesFilterAll => 'Alle';

  @override
  String get memoriesEmptyTitle => 'Nog geen herinneringen.';

  @override
  String get memoriesEmptyDesc =>
      'Begin met het vastleggen van de kleine momenten met je katten.';

  @override
  String get memoriesGlobalEmptyTitle => 'Je hebt nog geen herinneringen.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Kleine momenten met je katten worden hier verzameld.';

  @override
  String get memoriesGlobalEmptyCta => 'Voeg je eerste herinnering toe';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Nog geen herinneringen voor $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Bewaar een kleine herinnering die je samen beleefde.';

  @override
  String get memoriesFilterEmptyCta => 'Herinnering toevoegen';

  @override
  String get memoriesErrorTitle => 'Kan herinneringen niet laden';

  @override
  String get memoriesErrorDesc =>
      'Er is een fout opgetreden bij het laden van herinneringen. Probeer het opnieuw.';

  @override
  String get memoriesErrorRetry => 'Opnieuw proberen';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Open herinnering opgeslagen met $catName';
  }

  @override
  String get addMemoryTitle => 'Herinnering toevoegen';

  @override
  String get addMemorySubtitle => 'Bewaar een klein moment van vandaag.';

  @override
  String get editMemoryTitle => 'Herinnering bewerken';

  @override
  String get editMemorySubtitle => 'Werk deze herinnering bij.';

  @override
  String get memoryNoteLabel => 'Notitie';

  @override
  String get memoryNoteHint => 'Wat is er gebeurd?';

  @override
  String get memoryNoteHintLong =>
      'Wat is er vandaag gebeurd? bijv. Viel vandaag weer bij het raam in slaap...';

  @override
  String get memoryWhoWith => 'Met wie?';

  @override
  String get memoryPhotoSectionTitle =>
      'Een foto die je aan dit moment herinnert';

  @override
  String get memoryWhatHappened => 'Wat is er gebeurd?';

  @override
  String get memoryCatMoodSection => 'Zijn of haar stemming';

  @override
  String get memoryUserMoodSection => 'Hoe voelde jij je?';

  @override
  String get memoryWhenSection => 'Wanneer?';

  @override
  String get memorySaved => 'Opgeslagen ✓';

  @override
  String get memorySelectCat => 'Selecteer kat';

  @override
  String get memoryCatRequired => 'Selecteer een kat voor deze herinnering.';

  @override
  String get memoryPhotoLabel => 'Foto';

  @override
  String get memoryCatMoodLabel => 'Stemming van de kat';

  @override
  String get memoryUserMoodLabel => 'Jouw stemming';

  @override
  String get memoryDateLabel => 'Datum';

  @override
  String get memoryTimeLabel => 'Tijd';

  @override
  String get memoryDetailTitle => 'Herinnering detail';

  @override
  String get memoryNotFoundTitle => 'Herinnering niet gevonden';

  @override
  String get memoryNotFoundDesc =>
      'Deze herinnering is niet meer beschikbaar of is mogelijk verwijderd.';

  @override
  String get memoryMoodSectionTitle => 'Stemming';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Stemming kat: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Jouw stemming: $mood';
  }

  @override
  String get catDetailTitle => 'Kattenverhaal';

  @override
  String get catNotFoundTitle => 'Kat niet gevonden';

  @override
  String get catNotFoundDesc =>
      'Dit verhaal is niet meer beschikbaar of is mogelijk verwijderd.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Kleine momenten die jullie samen deelden. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Dit verhaal begint met de eerste herinnering.';

  @override
  String get catDetailMemoryCountSingle => '1 klein moment hier.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count kleine momenten hier.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Herinneringen';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herinneringen vastgelegd',
      one: '1 herinnering vastgelegd',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'Het verhaal begint nog maar net.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Hier kun je het eerste kleine moment met deze kat bewaren.';

  @override
  String get catDetailEmptyMemoriesCta => 'Eerste herinnering toevoegen';

  @override
  String get catDetailActionAddMemory => 'Herinnering toevoegen';

  @override
  String get catDetailNoteTitle => 'Notitie';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Foto van $name';
  }

  @override
  String get catDetailBackSemantic => 'Terug vanuit kattendetails';

  @override
  String get catDetailDeleteSemantic => 'Kat verwijderen';

  @override
  String get catDetailEditSemantic => 'Kat bewerken';

  @override
  String get profileTitle => 'Profiel';

  @override
  String get profileGreetingPrefix => 'Hallo';

  @override
  String get profileDefaultTitle => 'Jouw verhaal';

  @override
  String get profileSubtitle => 'Dit is jouw persoonlijke plekje in Meowoirs.';

  @override
  String get profileEditButton => 'Profiel bewerken';

  @override
  String get profileEditDialogTitle => 'Profiel bewerken';

  @override
  String get profileNicknameLabel => 'Bijnaam';

  @override
  String get profileNicknameHint => 'bijv. Luna';

  @override
  String get profileSelectAvatar => 'Kies avatar';

  @override
  String get profileSave => 'Opslaan';

  @override
  String get profileCancel => 'Annuleren';

  @override
  String get favoriteCatTitle => 'Favoriete kat';

  @override
  String get favoriteCatChange => 'Favoriete kat wijzigen';

  @override
  String get favoriteCatSelect => 'Favoriete kat kiezen';

  @override
  String get favoriteCatEmptyTitle => 'Je hebt nog geen favoriete kat.';

  @override
  String get favoriteCatEmptyCta => 'Voeg je eerste kat toe';

  @override
  String get favoriteCatNoneSelected => 'Nog geen favoriete kat gekozen.';

  @override
  String get favoriteCatDialogTitle => 'Kies favoriete kat';

  @override
  String get myStoryTitle => 'Mijn Verhaal';

  @override
  String get myStorySubtitle =>
      'Kleine momenten verzameld tussen jou en je katten.';

  @override
  String get myStoryViewAll => 'Bekijk heel het verhaal';

  @override
  String get myStoryYourStory => 'Jouw Meowoirs';

  @override
  String get myStoryCatsSection => 'Jouw katten';

  @override
  String get myStorySeeAll => 'Alles bekijken';

  @override
  String get myStoryMostRememberedTitle => 'Meest herinnerd';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herinneringen vastgelegd',
      one: '1 herinnering vastgelegd',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Recent moment';

  @override
  String get myStoryBeginningTitle => 'Je eerste moment in Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Jouw verhaal begint hier.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'De kleine momenten met je katten vormen na verloop van tijd jouw eigen verhaal.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Eerste herinnering toevoegen';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Eerste kat toevoegen';

  @override
  String get myStoryPartialEmptyTitle =>
      'Nog geen herinneringen om te vertellen.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Je katten zijn hier. Bewaar het eerste kleine moment dat je met ze deelde.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Eerste herinnering toevoegen';

  @override
  String get myStoryErrorTitle => 'Kan verhaal niet laden';

  @override
  String get myStoryErrorDesc =>
      'Er is een probleem opgetreden bij het laden van uw verhaal.';

  @override
  String get myStoryErrorRetry => 'Opnieuw proberen';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, meest herinnerde kat. $count herinneringen.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Je eerste moment in Meowoirs: $date';
  }

  @override
  String get statCats => 'Katten';

  @override
  String get statMemories => 'Momenten';

  @override
  String get statHome => 'Thuis';

  @override
  String get statStreet => 'Buiten';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsPrivacyLegal => 'Privacy en juridisch';

  @override
  String get settingsPrivacyPolicy => 'Privacybeleid';

  @override
  String get settingsTermsOfService => 'Algemene Voorwaarden';

  @override
  String get settingsAdPrivacy => 'Advertentie-privacy';

  @override
  String get privacyPendingTitle => 'Informatie';

  @override
  String get privacyPendingDesc =>
      'Onze voorwaarden en privacybeleid zijn binnenkort online beschikbaar.';

  @override
  String get umpNotRequired =>
      'Advertentie-privacyopties zijn niet vereist in jouw regio.';

  @override
  String get umpPrivacySubtitle =>
      'Advertentievoorkeuren en machtigingen beheren';

  @override
  String get settingsLanguage => 'App-taal';

  @override
  String get settingsAppLanguage => 'App-taal';

  @override
  String get settingsReachUs => 'Contacteer ons';

  @override
  String get reachUsThankYouTitle => 'Bedankt voor het gebruik van Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'We zijn blij dat elke kleine herinnering samen met jou een verhaal wordt.';

  @override
  String get reachUsActionSuggestion => 'Suggestie sturen';

  @override
  String get reachUsActionBug => 'Fout melden';

  @override
  String get reachUsActionContact => 'Schrijf ons';

  @override
  String get reachUsNoEmailApp => 'Geen e-mailapp gevonden op dit apparaat.';

  @override
  String get settingsApp => 'Applicatie';

  @override
  String versionFormat(String version) {
    return 'Versie $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Versie $version (Build $build)';
  }

  @override
  String get actionEdit => 'Bewerken';

  @override
  String get actionDelete => 'Verwijderen';

  @override
  String get actionCancel => 'Annuleren';

  @override
  String get actionSave => 'Opslaan';

  @override
  String get actionSaveChanges => 'Wijzigingen opslaan';

  @override
  String get actionBack => 'Terug';

  @override
  String get actionRetry => 'Opnieuw proberen';

  @override
  String get loading => 'Laden...';

  @override
  String get deleteCatTitle =>
      'Weet je zeker dat je deze kat wilt verwijderen?';

  @override
  String get deleteCatMessage =>
      'Het kattenprofiel wordt verwijderd. Opgeslagen herinneringen blijven bewaard.';

  @override
  String get deleteMemoryTitle =>
      'Weet je zeker dat je deze herinnering wilt verwijderen?';

  @override
  String get deleteMemoryMessage =>
      'Deze herinnering wordt permanent verwijderd.';

  @override
  String get errorGenericOperation =>
      'Er is een fout opgetreden tijdens de bewerking. Probeer het opnieuw.';

  @override
  String get catSaveError =>
      'Er is een fout opgetreden bij het opslaan van de kat. Probeer het opnieuw.';

  @override
  String get memorySaveError =>
      'Er is een fout opgetreden bij het opslaan van de herinnering. Probeer het opnieuw.';

  @override
  String get catDeleteError =>
      'Er is een fout opgetreden bij het verwijderen van de kat. Probeer het opnieuw.';

  @override
  String get memoryDeleteError =>
      'Er is een fout opgetreden bij het verwijderen van de herinnering. Probeer het opnieuw.';

  @override
  String get photoLoadFailed => 'Foto kon niet worden geladen';

  @override
  String get legalViewOnline => 'Online bekijken';

  @override
  String get legalDocumentClose => 'Sluiten';

  @override
  String get legalDataDeletion => 'Gegevens en verwijdering';

  @override
  String get legalThirdParty => 'Diensten van derden';

  @override
  String get legalAdvertisingConsent => 'Reclame en toestemming';

  @override
  String get legalDisclaimer => 'Juridische disclaimer';

  @override
  String get legalDocumentLoadError => 'Kan document niet laden.';

  @override
  String get legalDocumentRetry => 'Opnieuw proberen';

  @override
  String get onboardingSkip => 'OVERSLAAN';

  @override
  String get onboardingContinue => 'Doorgaan →';

  @override
  String get onboardingStep1Chap => 'DEEL I — HOOFDSTUK 01';

  @override
  String get onboardingStep1Badge => 'OCHTENDLICHT';

  @override
  String get onboardingStep1Quote => '«Als een zacht gefluister...»';

  @override
  String get onboardingStep1Intro => 'INLEIDENDE NOTITIE';

  @override
  String get onboardingStep1IntroSub => 'OPENING';

  @override
  String get onboardingStep1Title => 'Elke kat heeft een verhaal.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs is jouw persoonlijke plek om kleine momenten, foto\'s en verhalen met je katten te bewaren.';

  @override
  String get onboardingStep1FeatureTitle => 'Bouw je persoonlijke archief';

  @override
  String get onboardingStep1FeatureDesc =>
      'Creëer je eigen herinneringenarchief met foto\'s, notities en kleine momenten.';

  @override
  String get onboardingStep1Footer1 => 'MEOWOIRS ARCHIEF';

  @override
  String get onboardingStep1Footer2 => 'EERSTE PAGINA';

  @override
  String get onboardingStep2Chap => 'HOOFDSTUK II — DAGBOEKFRAGMENTEN';

  @override
  String get onboardingStep2Title => 'Bewaar de kleine momenten.';

  @override
  String get onboardingStep2Subtitle =>
      'Een foto, een paar woorden en het gevoel van dat moment.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Ochtendslaap';

  @override
  String get onboardingStep2Date => '14 oktober';

  @override
  String get onboardingStep2Mood => 'Vredig';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs maakt van gewone momenten kleine verhalen die je nooit wilt vergeten.';

  @override
  String get onboardingStep2Footer1 => 'PERSOONLIJK ARCHIEF';

  @override
  String get onboardingStep2Footer2 => 'KLEINE MOMENTEN';

  @override
  String get onboardingStep3Chap => 'HOOFDSTUK III — IN JOUW VERHAAL';

  @override
  String get onboardingStep3Title => 'Elke kat kan in jouw verhaal horen.';

  @override
  String get onboardingStep3Desc =>
      'Van de kat in huis tot een vriend die je op straat ontmoet, bewaar de kleine momenten die je leven raken.';

  @override
  String get onboardingStep3HomeBadge => 'THUIS';

  @override
  String get onboardingStep3HomeTitle => 'Het verhaal van ons thuis';

  @override
  String get onboardingStep3StreetBadge => 'STRAATVERHAAL';

  @override
  String get onboardingStep3StreetTitle => 'Geest van de straat';

  @override
  String get onboardingStep3StreetSubtitle =>
      'Olijfje — Oude vriend uit de buurt';

  @override
  String get onboardingStep3FeatureTitle => 'Thuis of op straat';

  @override
  String get onboardingStep3FeatureDesc =>
      'Neem de katten thuis of die je op straat tegenkomt op in je eigen verhaal.';

  @override
  String get onboardingStep3Footer1 => 'MEOWOIRS ARCHIEF';

  @override
  String get onboardingStep3Footer2 => 'ELKE KAT';

  @override
  String get onboardingStep4Chap => 'HOOFDSTUK IV • PRIVACY & VERTROUWEN';

  @override
  String get onboardingStep4Title => 'Jouw verhaal is van jou.';

  @override
  String get onboardingStep4Desc =>
      'Je herinneringen en foto\'s blijven op je apparaat. Meowoirs slaat ze niet op eigen servers op en vereist geen account of cloudsynchronisatie.';

  @override
  String get onboardingStep4FeatureTitle => 'Blijft op je apparaat';

  @override
  String get onboardingStep4FeatureDesc =>
      'Je katprofielen, foto\'s, notities en herinneringen worden lokaal opgeslagen.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Ik heb het Privacybeleid gelezen en ga akkoord.';

  @override
  String get onboardingStep4PrivacyLink => 'Privacybeleid';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Ik heb de Gebruiksvoorwaarden gelezen en ga akkoord.';

  @override
  String get onboardingStep4TermsLink => 'Gebruiksvoorwaarden';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Ik heb het Privacybeleid en de Gebruiksvoorwaarden gelezen en ga akkoord.';

  @override
  String get onboardingStep4Start => 'Meowoirs starten →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • PERSOONLIJK ARCHIEF';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Warme oranje kat';

  @override
  String get avatarDescSageCat => 'Rustige saliekat';

  @override
  String get avatarDescLavenderCat => 'Dromerige lavendelkat';

  @override
  String get avatarDescCuriousCat => 'Nieuwsgierige kat';

  @override
  String get avatarDescCozyCat => 'Gezellige slapende kat';

  @override
  String get avatarDescGentlePaw => 'Zacht pootje';

  @override
  String get avatarDescStarGazer => 'Kat onder de sterren';

  @override
  String get avatarDescBookCat => 'Lezende kat';

  @override
  String get avatarDescSunlitCat => 'Kat in het zonlicht';

  @override
  String get avatarDescWhiskerHeart => 'Snorharen hartje';

  @override
  String get debugPanelUnlocked => 'Ontwikkelaarspaneel ontgrendeld';

  @override
  String get debugOnboardingCompleted => 'Introductie voltooid';

  @override
  String get debugAcceptedLegalVersion => 'Geaccepteerde juridische versie';

  @override
  String get debugResetOnboarding => 'ONTWIKKELAAR: INTRODUCTIE RESETTEN';

  @override
  String get debugOnboardingResetToast => 'Introductiestatus gereset';

  @override
  String get profileNicknamePlaceholder => 'bijv: Luna';

  @override
  String get favoriteCatSectionTitle => 'Favoriete kat';

  @override
  String get favoriteCatChangeButton => 'Favoriete kat wijzigen';

  @override
  String get favoriteCatSelectButton => 'Favoriete kat kiezen';

  @override
  String get myStorySectionTitle => 'Mijn verhaal';

  @override
  String get profileSettingsButton => 'Instellingen';

  @override
  String get tooltipBack => 'Terug';

  @override
  String get semanticsSelected => 'geselecteerd';

  @override
  String get semanticsNotSelected => 'niet geselecteerd';

  @override
  String get moodHappy => 'Vrolijk';

  @override
  String get moodCurious => 'Nieuwsgierig';

  @override
  String get moodSleepy => 'Slaperig';

  @override
  String get moodPlayful => 'Speels';

  @override
  String get moodCalm => 'Rustig';

  @override
  String get moodAffectionate => 'Liefdevol';

  @override
  String get moodPeaceful => 'Vredig';

  @override
  String get moodNostalgic => 'Verlangend';

  @override
  String get moodJoyful => 'Blij';

  @override
  String get moodEmotional => 'Emotioneel';

  @override
  String addMemorySelectDate(String date) {
    return 'Selecteer datum: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Kat toevoegen';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Herinnering van $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'De kleine momenten die je met je katten deelt, worden vanzelf jouw eigen verhaal.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Je katten zijn hier. Bewaar het eerste kleine moment dat je met ze deelt.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zijn hier $count kleine momenten',
      one: 'is hier 1 klein moment',
    );
    return 'Van $catName $_temp0 bewaard.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Je hebt $memoriesCount kleine momenten verzameld met $catsCount vrienden. Warme momenten thuis en kleine straatverhalen samen.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Je hebt $memoriesCount kleine momenten verzameld met $catsCount katten. Na verloop van tijd vormen deze momenten jouw Meowoirs-verhaal.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Privacybeleid';

  @override
  String get legalTitleTermsOfService => 'Servicevoorwaarden';

  @override
  String get legalTitleDataDeletion => 'Beleid voor gegevensverwijdering';

  @override
  String get legalTitleThirdPartyServices => 'Diensten van derden';

  @override
  String get legalTitleAdvertisingAndConsent => 'Reclame en toestemmingsbeleid';

  @override
  String get legalTitleLegalDisclaimer => 'Juridische disclaimer';

  @override
  String get memoriesViewMenuLabel => 'Weergave';

  @override
  String get memoriesViewMenuSemantic => 'Weergave-opties';

  @override
  String get memoriesViewModeTiles => 'Tegels';

  @override
  String get memoriesViewModeLargeIcons => 'Grote pictogrammen';

  @override
  String get memoriesViewModeSmallIcons => 'Kleine pictogrammen';

  @override
  String get memoriesViewModeList => 'Lijst';

  @override
  String get memoriesViewModeContent => 'Inhoud';

  @override
  String get profileTryOtherAppsTitle => 'Probeer onze andere apps';

  @override
  String get profileTryOtherAppsSubtitle => 'Ontdek meer apps van LIMANEX';

  @override
  String get profileComingSoonTitle => 'Binnenkort';

  @override
  String get profileComingSoonSubtitle => 'Bekijk aankomende functies';

  @override
  String get limanexAppsPageTitle => 'Probeer onze andere apps';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Met zorg gemaakt door LIMANEX. Ontdek andere doordachte applicaties van onze studio.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Beheer je medische documenten, volg afspraken en stel dagelijkse medicijnherinneringen privé in op je eigen apparaat.';

  @override
  String get vitaCaseCtaExplore => 'Ontdek VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Kan de winkellink niet openen op dit apparaat.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'VitaCase-voorbeeld';

  @override
  String get comingSoonPageTitle => 'Binnenkort';

  @override
  String get comingSoonHeaderIntro =>
      'Er komen spannende nieuwe functies aan om Meowoirs nog specialer te maken!';

  @override
  String get comingSoonFeature1Title => 'Herinneringscollage';

  @override
  String get comingSoonFeature1Desc =>
      'Maak, bewerk, bewaar, heropen, verwijder en exporteer prachtige herinneringscollages met 2–6 foto\'s en drie sjablonen, met optionele titel, datum en kat.';

  @override
  String get comingSoonFeature2Title => 'Kattentijdlijn';

  @override
  String get comingSoonFeature2Desc =>
      'Breng de herinneringen van een kat samen in chronologische volgorde, met datumnavigatie, eerste ontmoetingen en belangrijke momenten.';

  @override
  String get comingSoonFeature3Title => 'Op deze dag';

  @override
  String get comingSoonFeature3Desc =>
      'Herontdek herinneringen die op dezelfde datum in eerdere jaren zijn opgeslagen en breng oude foto\'s en dierbare momenten weer tot leven.';

  @override
  String get comingSoonFeature4Title => 'Ons verhaal';

  @override
  String get comingSoonFeature4Desc =>
      'Een persoonlijke verhaalpagina met de datum waarop je je kat hebt ontmoet, bijzondere mijlpalen, geselecteerde foto\'s en speciale herinneringen.';

  @override
  String get comingSoonFeature5Title => 'Herinneringsmeldingen';

  @override
  String get comingSoonFeature5Desc =>
      'Optionele lokale herinneringen, voorkeuren en rustige meldingen om waardevolle herinneringen opnieuw te bekijken.';

  @override
  String get comingSoonFeature6Title => 'Archiefverbeteringen';

  @override
  String get comingSoonFeature6Desc =>
      'Verbeterde zoekfunctie, datum- en katfilters, favorieten en snellere navigatie door het archief.';

  @override
  String get comingSoonFeature7Title => 'Deelbare herinneringsontwerpen';

  @override
  String get comingSoonFeature7Desc =>
      'Meer collage-indelingen, extra visuele thema\'s en exportformaten in story-stijl om geselecteerde herinneringen te delen.';

  @override
  String get comingSoonFeature8Title => 'Persoonlijke archieftools';

  @override
  String get comingSoonFeature8Desc =>
      'Lokale export- en herstelopties voor je archief, verbeterde bestandsintegriteit, opslagbeheer en bescherming tegen gegevensverlies.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Ik heb het privacybeleid gelezen en ga ermee akkoord.';

  @override
  String get legalConsentExitApp => 'App sluiten';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Juridische versie $version · Van kracht op $date';
  }

  @override
  String get legalConsentGateDescription =>
      'We hebben ons privacybeleid en onze servicevoorwaarden bijgewerkt. Lees en accepteer de bijgewerkte documenten om Meowoirs te blijven gebruiken.';

  @override
  String get legalConsentGateTitle => 'Bijgewerkt privacybeleid en voorwaarden';

  @override
  String get legalConsentReadDocumentHint => 'Tik om te lezen';

  @override
  String get legalConsentDeclinedNotice =>
      'Acceptatie van beide documenten is vereist om Meowoirs te gebruiken.';

  @override
  String get legalConsentReviewSectionTitle =>
      'Bijgewerkte documenten bekijken';

  @override
  String get legalConsentAcceptContinue => 'Accepteren en doorgaan';

  @override
  String get legalConsentTermsCheckbox =>
      'Ik heb de servicevoorwaarden gelezen en ga ermee akkoord.';

  @override
  String get legalTitleKvkkNotice => 'KVKK-privacyverklaring (Turks)';

  @override
  String get legalTitleGdprNotice => 'AVG-privacyverklaring (EU / EER / VK)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Juridische versie $version · Ingangsdatum: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Terug naar Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Bedankt voor je steun. Je Premium-voordelen zijn actief op dit apparaat.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium is actief';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Gebruik Meowoirs zonder banners of tussentijdse advertenties zolang je abonnement actief is.';

  @override
  String get premiumBenefitAdFreeTitle => 'Advertentievrije ervaring';

  @override
  String get premiumBenefitCollageDesc =>
      'Krijg direct toegang zodra de aankomende collagefunctie in Meowoirs verschijnt.';

  @override
  String get premiumBenefitCollageTitle => 'Herinneringscollage (Binnenkort)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Gebruik huidige en aankomende Premium-functies zodra ze beschikbaar komen.';

  @override
  String get premiumBenefitImmediateTitle => 'Directe Premium-toegang';

  @override
  String get premiumBenefitsTitle => 'Wat Premium ontgrendelt';

  @override
  String get premiumBillingMonthly => 'Maandelijks gefactureerd';

  @override
  String get premiumBillingSixMonths => 'Elke 6 maanden gefactureerd';

  @override
  String get premiumBillingThreeMonths => 'Elke 3 maanden gefactureerd';

  @override
  String get premiumChoosePlanTitle => 'Kies je abonnement';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Start $days dagen gratis';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Doorgaan • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Abonneren';

  @override
  String get premiumEntrySubtitle =>
      'Advertentievrij & aankomende Premium-functies';

  @override
  String get premiumHeroPill => 'Elke kat verdient een rustig dagboek';

  @override
  String get premiumHeroSubtitle =>
      'Steun Meowoirs voor een advertentievrije ervaring en directe toegang tot Premium-functies.';

  @override
  String get premiumHeroTitle => 'Bewaar je verhalen zonder onderbrekingen';

  @override
  String get premiumManageSubscription => 'Abonnement beheren';

  @override
  String get premiumOfferingsLoading => 'Abonnementen laden uit de store...';

  @override
  String get premiumOfferingsUnavailable =>
      'Abonnementen van de store zijn momenteel niet beschikbaar op dit apparaat.';

  @override
  String get premiumPlanMonthly => 'Maandelijks';

  @override
  String get premiumPlanSixMonths => '6 maanden';

  @override
  String get premiumPlanThreeMonths => '3 maanden';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Je hebt al een actief abonnement. Je status is vernieuwd.';

  @override
  String get premiumPurchaseCancelled =>
      'Aankoop geannuleerd. Er is niets in rekening gebracht.';

  @override
  String get premiumPurchaseFailed =>
      'De aankoop kon nu niet worden voltooid. Probeer het opnieuw.';

  @override
  String get premiumPurchaseInProgress =>
      'Er is al een andere aankoop- of herstelactie bezig.';

  @override
  String get premiumPurchaseNetworkError =>
      'Netwerkfout bij het verbinden met de store. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get premiumPurchasePending =>
      'Je aankoop wacht op bevestiging van de store. Premium wordt automatisch geactiveerd zodra dit is voltooid.';

  @override
  String get premiumPurchaseSuccess =>
      'Welkom bij Meowoirs Premium! Je abonnement is nu actief.';

  @override
  String get premiumRenewalNotice =>
      'Abonnementen worden automatisch verlengd, tenzij ze vóór verlenging volgens de regels van de store worden opgezegd in de accountinstellingen van je store.';

  @override
  String get premiumRestoreEmpty =>
      'Geen actief Premium-abonnement gevonden voor dit store-account.';

  @override
  String get premiumRestoreFailed =>
      'Aankopen kunnen nu niet worden hersteld. Probeer het opnieuw.';

  @override
  String get premiumRestorePurchases => 'Aankopen herstellen';

  @override
  String get premiumRestoreSuccess =>
      'Je Meowoirs Premium-abonnement is hersteld.';

  @override
  String get premiumTransparencyNotice =>
      'Je katten, herinneringen, notities en foto\'s blijven altijd lokaal op je apparaat. Opzeggen verwijdert nooit opgeslagen herinneringen.';

  @override
  String premiumTrialBadge(int days) {
    return '$days dagen gratis proberen';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Inclusief $days dagen gratis proefperiode indien van toepassing; daarna $price per periode tenzij vooraf opgezegd.';
  }

  @override
  String get premiumActiveThanks =>
      'Bedankt dat je ons steunt met het Meowoirs Support Pack! ❤️';

  @override
  String get premiumActiveDescription =>
      'Bedankt dat je ons helpt de verhalen van je katten te bewaren. Je Premium-voordelen zijn nu actief.';

  @override
  String get premiumActiveBenefitsTitle => 'Jouw Premium-voordelen';

  @override
  String get premiumActiveBenefitAdFree => 'Advertentievrije ervaring';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Direct toegang tot Premium-functies';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Toegang tot nieuwe Premium-functies zodra ze verschijnen';

  @override
  String get premiumMembershipTitle => 'Lidmaatschapsgegevens';

  @override
  String get premiumDetailPlan => 'Abonnement';

  @override
  String get premiumDetailStatus => 'Abonnementsstatus';

  @override
  String get premiumDetailNextRenewal => 'Volgende verlenging';

  @override
  String get premiumDetailAccessUntil => 'Toegang eindigt op';

  @override
  String get premiumDetailRenewalPrice => 'Verlengingsprijs';

  @override
  String get premiumStatusActiveRenewing =>
      'Actief · Wordt automatisch verlengd';

  @override
  String get premiumStatusTrial =>
      'Gratis proefperiode · Wordt automatisch verlengd';

  @override
  String get premiumStatusCancelled => 'Opgezegd · Actief tot de einddatum';

  @override
  String get premiumStatusNonRenewing =>
      'Actief · Wordt niet automatisch verlengd';

  @override
  String get premiumStatusBillingIssue =>
      'Betalingsprobleem · Controleer je betaalmethode';

  @override
  String get premiumDetailsPartial =>
      'Sommige abonnementsgegevens zijn nu niet beschikbaar in de store. Tik op Abonnement beheren voor actuele gegevens.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Je abonnement wordt elke factuurperiode automatisch verlengd, tenzij je het opzegt. De betaling wordt via je Google Play-account in rekening gebracht. Je kunt je abonnement op elk moment beheren of opzeggen in je Google Play-instellingen.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return '$days dagen gratis proberen: tijdens de proefperiode betaal je niets. De eerste betaling ($price) wordt aan het einde van de proefperiode via je store-account afgeschreven. Daarna wordt het abonnement $period verlengd voor $price, tenzij je opzegt.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'elke maand';

  @override
  String get premiumRenewalPeriodThreeMonths => 'elke 3 maanden';

  @override
  String get premiumRenewalPeriodSixMonths => 'elke 6 maanden';

  @override
  String get diagnosticsConsentCheckbox =>
      'Ik sta het optioneel verzenden van technische fout- en crashrapporten toe om de stabiliteit van de app te verbeteren. Deze voorkeur is optioneel en kan op elk moment worden gewijzigd.';

  @override
  String get settingsDiagnosticsSectionTitle => 'Diagnostiek & Crashrapporten';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Optionele Technische Fout- en Crashrapporten';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Verstuurt alleen technische crash- en foutrapporten om de stabiliteit van de app te verbeteren; je katten, herinneringen en foto\'s worden nooit gedeeld. Je kunt dit op elk moment uitschakelen.';

  @override
  String get collageTitle => 'Collage';

  @override
  String get collageCreate => 'Collage maken';

  @override
  String get collageMyCollages => 'Mijn collages';

  @override
  String get collageChooseTemplate => 'Sjabloon kiezen';

  @override
  String get collageChoosePhotos => 'Foto\'s kiezen';

  @override
  String get collageSelectFromMemories => 'Uit herinneringen kiezen';

  @override
  String get collageSelectedPhotos => 'Geselecteerde foto\'s';

  @override
  String get collageReplacePhoto => 'Foto vervangen';

  @override
  String get collageRemovePhoto => 'Foto verwijderen';

  @override
  String get collageReorderPhotos => 'Foto\'s herschikken';

  @override
  String get collagePreview => 'Voorbeeld';

  @override
  String get collageSave => 'Collage opslaan';

  @override
  String get collageExportPng => 'PNG exporteren';

  @override
  String get collageShare => 'Collage delen';

  @override
  String get collageSaveToGallery => 'Opslaan in galerij';

  @override
  String get collageDelete => 'Collage verwijderen';

  @override
  String get collageEmptyArchive => 'Leeg archief';

  @override
  String get collagePremiumEarlyAccess => 'Premium vroege toegang';

  @override
  String get collageComingSoon => 'Binnenkort';

  @override
  String get collagePermissionDenied => 'Toestemming geweigerd';

  @override
  String get collageExportFailed => 'Exporteren mislukt';

  @override
  String get collageSharingFailed => 'Delen mislukt';

  @override
  String get collageGallerySaveFailed => 'Opslaan in galerij mislukt';

  @override
  String get collageRetry => 'Opnieuw proberen';

  @override
  String get collageUnsavedChanges => 'Niet-opgeslagen wijzigingen';

  @override
  String get collageDiscardChanges => 'Wijzigingen negeren';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Je opgeslagen kattenherinneringscollages verschijnen hier.';

  @override
  String get collageDeleteConfirmTitle => 'Collage verwijderen?';

  @override
  String get collageDeleteConfirmMessage =>
      'Hiermee wordt de opgeslagen collage uit Meowoirs verwijderd. Je originele galerijfoto\'s en kattenherinneringen worden niet verwijderd.';

  @override
  String get collageUnsavedChangesMessage =>
      'Je hebt niet-opgeslagen wijzigingen. Verwerpen en sluiten?';

  @override
  String get collageKeepEditing => 'Verder bewerken';

  @override
  String get collageSavedSuccess => 'Collage opgeslagen';

  @override
  String get collageExportSuccess => 'PNG geëxporteerd';

  @override
  String get collageGallerySaveSuccess => 'Opgeslagen in galerij';

  @override
  String get collageShareSuccess => 'Klaar om te delen';

  @override
  String get collageComingSoonDescription =>
      'Herinneringscollage komt binnenkort. Je kattenherinneringen en foto\'s blijven veilig op je apparaat.';

  @override
  String get collageEarlyAccessDescription =>
      'Ontgrendel Herinneringscollage nu met Meowoirs Premium of wacht op gratis toegang.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Gratis voor iedereen over $days dagen';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Gratis voor iedereen over $hours uur';
  }

  @override
  String get collageUnlockWithPremium => 'Ontgrendelen met Premium';

  @override
  String get collageEntitlementLoading => 'Abonnementsstatus controleren...';

  @override
  String get collageEntitlementError =>
      'Abonnementsstatus kon nu niet worden gecontroleerd. Je opgeslagen collages blijven veilig.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'Vroege toegang is momenteel vergrendeld. Je kunt je bestaande collages nog steeds bekijken, delen en opslaan.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max foto\'s';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Selecteer tussen $min en $max foto\'s voor dit sjabloon.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count geselecteerde foto(\'s) passen niet in dit sjabloon en blijven bewaard in je selectie.';
  }

  @override
  String get collageFromDeviceGallery => 'Apparaatgalerij';

  @override
  String get collageNoMemoryPhotos =>
      'Nog geen herinneringsfoto\'s beschikbaar.';

  @override
  String get collageBrokenPhotoNotice =>
      'Sommige fotobestanden zijn niet meer beschikbaar op dit apparaat.';

  @override
  String get collageSlotTapHint =>
      'Tik op een fotovak om het te vervangen of te verwijderen.';

  @override
  String get collageMoveLeft => 'Eerder zetten';

  @override
  String get collageMoveRight => 'Later zetten';

  @override
  String get collageOpen => 'Openen';

  @override
  String get collageEdit => 'Bewerken';

  @override
  String get collageConfirm => 'Bevestigen';

  @override
  String get collageCancel => 'Annuleren';

  @override
  String get collageTemplateClassicGrid => 'Klassiek raster';

  @override
  String get collageTemplateTwoPhoto => '2 foto\'s';

  @override
  String get collageTemplateThreePhoto => '3 foto\'s';

  @override
  String get collageTemplateFourPhotoGrid => '4-fotoraster';

  @override
  String get collageTemplateFivePhoto => '5 foto\'s';

  @override
  String get collageTemplateSixPhoto => '6 foto\'s';

  @override
  String get collageTemplateVerticalStory => 'Verticale story';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Herinneringsbord';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Maak aangepaste collages van je foto\'s.';

  @override
  String get profileCollageLaunchPending =>
      'De 90-daagse vroege toegangsperiode begint op de releasedatum.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Gratis voor iedereen over ${days}d ${hours}u ${minutes}m';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE ONTGRENDELT OVER';

  @override
  String get collageCountdownDaysLabel => 'DAGEN';

  @override
  String get collageCountdownHoursLabel => 'UUR';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'Het openbare aftellen is nog niet begonnen. Het start bij de officiële release of ontgrendel direct met Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Ontgrendelt in jouw lokale tijd: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Voorbeeldweergaven';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Bekijk alle 9 sjablonen met voorbeelden voordat je je eigen collage maakt.';

  @override
  String get collagePreviewModeBadge => 'Voorbeeldmodus';

  @override
  String get collageAccessUnlockedTitle => 'Collage-toegang ontgrendeld';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage is nu gratis voor iedereen. Geëxporteerde afbeeldingen van gratis accounts bevatten MEOWOIRS-branding.';

  @override
  String get collageBrandingSettingTitle => 'Branding op collage';

  @override
  String get collageBrandingShow => 'Branding tonen';

  @override
  String get collageBrandingHide => 'Branding verbergen';

  @override
  String get collageBrandingPremiumDesc =>
      'Kies of geëxporteerde collages het MEOWOIRS-logo en de naam in een willekeurige hoek bevatten.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Geëxporteerde collages van gratis accounts bevatten altijd MEOWOIRS-branding. Upgrade naar Premium om dit te verbergen.';

  @override
  String get settingsCollageSectionTitle => 'Collage';

  @override
  String get collageUiCanvas => 'Canvas';

  @override
  String get collageUiLayout => 'Lay-out';

  @override
  String get collageUiPhotos => 'Foto\'s';

  @override
  String get collageUiText => 'Tekst';

  @override
  String get collageUiStickers => 'Stickers';

  @override
  String get collageUiBorder => 'Rand';

  @override
  String get collageUiPreview => 'Voorbeeld';

  @override
  String get collageUiUndo => 'Ongedaan maken';

  @override
  String get collageUiRedo => 'Opnieuw';

  @override
  String get collageUiSave => 'Opslaan';

  @override
  String get collageUiExport => 'Exporteren';

  @override
  String get collageUiDuplicate => 'Dupliceren';

  @override
  String get collageUiFront => 'Naar voren';

  @override
  String get collageUiForward => 'Vooruit';

  @override
  String get collageUiBackward => 'Achteruit';

  @override
  String get collageUiBack => 'Terug';

  @override
  String get collageUiDelete => 'Verwijderen';

  @override
  String get collageUiBlendMode => 'Mengmodus';

  @override
  String get collageUiAddPhotos => 'Foto\'s toevoegen';

  @override
  String get collageUiMemories => 'Herinneringen';

  @override
  String get collageUiReplace => 'Vervangen';

  @override
  String get collageUiSwap => 'Wisselen';

  @override
  String get collageUiRemove => 'Weghalen';

  @override
  String get collageUiCover => 'Bedekken';

  @override
  String get collageUiContain => 'Passend';

  @override
  String get collageUiFill => 'Vullen';

  @override
  String get collageUiZoom => 'Zoomen';

  @override
  String get collageUiRotate => 'Draaien';

  @override
  String get collageUiCropTop => 'Boven bijsnijden';

  @override
  String get collageUiCropBottom => 'Onder bijsnijden';

  @override
  String get collageUiCropLeft => 'Links bijsnijden';

  @override
  String get collageUiCropRight => 'Rechts bijsnijden';

  @override
  String get collageUiBrightness => 'Helderheid';

  @override
  String get collageUiContrast => 'Contrast';

  @override
  String get collageUiSaturation => 'Verzadiging';

  @override
  String get collageUiWarmth => 'Warmte';

  @override
  String get collageUiVignette => 'Vignet';

  @override
  String get collageUiAngle => 'Hoek';

  @override
  String get collageUiAddText => 'Tekst toevoegen';

  @override
  String get collageUiFont => 'Lettertype';

  @override
  String get collageUiSize => 'Grootte';

  @override
  String get collageUiBold => 'Vet';

  @override
  String get collageUiItalic => 'Cursief';

  @override
  String get collageUiAlignLeft => 'Links';

  @override
  String get collageUiAlignCenter => 'Midden';

  @override
  String get collageUiAlignRight => 'Rechts';

  @override
  String get collageUiShadow => 'Schaduw';

  @override
  String get collageUiOutline => 'Omlijning';

  @override
  String get collageUiOutlineColor => 'Omlijningskleur';

  @override
  String get collageUiSolid => 'Effen kleur';

  @override
  String get collageUiGradient => 'Verloop';

  @override
  String get collageUiPattern => 'Patroon';

  @override
  String get collageUiImage => 'Afbeelding';

  @override
  String get collageUiChooseBackgroundPhoto => 'Achtergrondfoto kiezen';

  @override
  String get collageUiClearImage => 'Afbeelding wissen';

  @override
  String get collageUiCanvasMargin => 'Canvasmarge';

  @override
  String get collageUiPhotoSpacing => 'Fototussenruimte';

  @override
  String get collageUiPhotoBorder => 'Fotokader';

  @override
  String get collageUiPhotoBorderColor => 'Kaderkleur';

  @override
  String get collageUiCornerRadius => 'Hoekradius';

  @override
  String get collageUiEmojiStickers => 'Emoji-stickers';

  @override
  String get collageUiShapes => 'Vormen';

  @override
  String get collageUiShapeColor => 'Vormkleur';

  @override
  String get collageUiOverlayBlendMode => 'Mengmodus';

  @override
  String get collageUiLayerOrder => 'Laagvolgorde en acties';

  @override
  String get collageUiTextCardColors => 'Tekst- en kaartkleuren';

  @override
  String get collageUiTextContentLabel =>
      'Meertalige tekst (Unicode ondersteund)';

  @override
  String get collageUiBackground => 'Achtergrond';

  @override
  String get collageStudioTitle => 'Collagestudio';

  @override
  String get collageStudioHeroTitle =>
      'Jouw herinneringen, prachtig gerangschikt';

  @override
  String get collageStudioHeroSubtitle =>
      'Ontdek gecureerde editorialstijlen en maak ze van jou.';

  @override
  String get collageStudioCreate => 'Collage maken';

  @override
  String get collageStudioExplore => 'Stijlen ontdekken';

  @override
  String get collageStudioFeaturedTitle => 'Uitgelichte stijlen';

  @override
  String get collageStudioToolsTitle => 'Studiotools';

  @override
  String get collageStudioCatAll => 'Alles';

  @override
  String get collageStudioCatEditorial => 'Editorial';

  @override
  String get collageStudioCatLuxury => 'Luxe';

  @override
  String get collageStudioCatStory => 'Verhaal';

  @override
  String get collageStudioCatFilm => 'Film';

  @override
  String get collageStudioCatMinimal => 'Minimalistisch';

  @override
  String get collageStudioCatTravel => 'Reizen';

  @override
  String get collageStudioEditDesign => 'Dit ontwerp bewerken';

  @override
  String get collageStudioDetailLayout => 'Lay-out';

  @override
  String get collageStudioDetailStyle => 'Stijl';

  @override
  String get collageStudioDetailAbout => 'Over';

  @override
  String get collageStudioDetailTechniques => 'Technieken';

  @override
  String get collageStudioSampleNote =>
      'Voorbeelden gebruiken meegeleverde voorbeeldfoto\'s — je foto\'s blijven privé.';

  @override
  String get collageStudioGroupPhoto => 'Foto';

  @override
  String get collageStudioGroupText => 'Tekst';

  @override
  String get collageStudioGroupLayers => 'Lagen';

  @override
  String get collageStudioGroupBackground => 'Achtergrond';

  @override
  String get collageStudioGroupCreative => 'Creatief';

  @override
  String get collageStudioGroupExport => 'Exporteren';

  @override
  String get collageCountdownSecondsLabel => 'SECONDEN';

  @override
  String get collageGalleryCountdownTitle => 'De grote onthulling';

  @override
  String get collageGalleryFreeDesignBadge => 'GRATIS';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 designs zijn voor altijd gratis te bewerken. Premium ontgrendelt de volledige collectie.';

  @override
  String get premiumUnlockDialogTitle => 'Ontketen je creativiteit';

  @override
  String get premiumUnlockDialogDescription =>
      'Ontgrendel alle collage-designs en geniet van de complete MEOWOIRS creatieve ervaring.';

  @override
  String get premiumUnlockFeatureTemplates => 'Alle premium collagesjablonen.';

  @override
  String get premiumUnlockFeatureLayouts => 'Exclusieve creatieve layouts.';

  @override
  String get premiumUnlockFeatureAdFree => 'Reclamevrije ervaring.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Directe toegang tot nieuwe functies.';

  @override
  String get premiumUnlockFeatureBranding => 'Premium brandingbediening.';

  @override
  String get premiumUnlockExploreButton => 'Premium ontdekken';

  @override
  String get premiumUnlockLaterButton => 'Misschien later';

  @override
  String get premiumUnlockCountdownCaption =>
      'Of wacht — alle designs worden gratis ontgrendeld over:';

  @override
  String get premiumStorekitPreviewBadge =>
      'StoreKit-voorbeeld — prijzen zijn simulator-testwaarden; aankopen zijn uitgeschakeld in deze preview-build.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Preview-build: aankopen zijn uitgeschakeld. Abonneren werkt in de App Store-versie.';
}
