// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Każdy kot ma swoją historię';

  @override
  String get navHome => 'Główna';

  @override
  String get navCats => 'Moje Koty';

  @override
  String get navMemories => 'Wspomnienia';

  @override
  String get navProfile => 'Profil';

  @override
  String get navMyStory => 'Moja Historia';

  @override
  String get fabAddMemory => 'Dodaj wspomnienie';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Nie masz jeszcze żadnych wspomnień...';

  @override
  String get homeEmptyDesc =>
      'Małe chwile, które dzielisz ze swoimi kotami, z czasem staną się Twoją własną historią.';

  @override
  String get homeEmptyAddMemory => 'Dodaj pierwsze wspomnienie';

  @override
  String get homeEmptyAddCat => 'Dodaj pierwszego kota';

  @override
  String get homeCatsSectionTitle => 'Twoje koty';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kociej historii',
      many: '$count kocich historii',
      few: '$count kocie historie',
      one: '1 kocia historia',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Ostatnie wspomnienia';

  @override
  String get homeRecentMemoriesViewAll => 'Zobacz wszystkie';

  @override
  String get homeCatsNoMemoriesTitle => 'Twoje koty już tu są.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Zachowaj pierwsze wspomnienie, które z nimi dzielisz.';

  @override
  String get catsTitle => 'Moje koty';

  @override
  String get catsActionNewCat => 'Nowy kot';

  @override
  String get catsSubtitleDefault => 'Małe historie dotykające Twojego życia.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'W Twoim życiu: $summary';
  }

  @override
  String get catsFilterAll => 'Wszystkie';

  @override
  String get catsFilterHome => 'Domowe';

  @override
  String get catsFilterStreet => 'Uliczne';

  @override
  String get catsEmptyTitle => 'Nie masz jeszcze żadnego kota.';

  @override
  String get catsEmptyDesc =>
      'Rozpocznij swoją historię, dodając kota ze swojego życia.';

  @override
  String get catsEmptyAddCat => 'Dodaj pierwszego kota';

  @override
  String get catsFilterEmptyHome => 'Nie dodano jeszcze kota domowego.';

  @override
  String get catsFilterEmptyHomeCta => 'Dodaj kota domowego';

  @override
  String get catsFilterEmptyStreet => 'Nie dodano jeszcze kota ulicznego.';

  @override
  String get catsFilterEmptyStreetCta => 'Dodaj kota ulicznego';

  @override
  String get catsFilterEmptyAll => 'Nie znaleziono kotów.';

  @override
  String get catsFilterEmptyAllCta => 'Dodaj kota';

  @override
  String get catTypeHome => 'Kot domowy';

  @override
  String get catTypeStreet => 'Kot uliczny';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wspomnienia',
      many: '$count wspomnień',
      few: '$count wspomnienia',
      one: '1 wspomnienie',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount domowych · $streetCount ulicznych';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kota',
      many: '$count kotów',
      few: '$count koty',
      one: '1 kot',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return 'Zdjęcie kota $name';
  }

  @override
  String get addCatTitle => 'Dodaj kota';

  @override
  String get addCatSubtitle => 'Jego historia zaczyna się tutaj.';

  @override
  String get editCatTitle => 'Edytuj kota';

  @override
  String get editCatSubtitle => 'Zaktualizuj szczegóły.';

  @override
  String get catNameLabel => 'Imię kota';

  @override
  String get catNameHint => 'np. Minnoş';

  @override
  String get catNameRequired => 'Proszę podać imię kota.';

  @override
  String get catNoteLabel => 'Osobista notatka';

  @override
  String get catNoteHint => 'Kilka słów o tym kocie...';

  @override
  String get catPhotoLabel => 'Zdjęcie';

  @override
  String get catTypeLabel => 'Typ kota';

  @override
  String get catTypeHomeDesc => 'Twój towarzysz w domu';

  @override
  String get catTypeStreetDesc => 'Twój przyjaciel z ulicy';

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get changePhoto => 'Zmień';

  @override
  String get removePhoto => 'Usuń';

  @override
  String get addPhotoSemantic => 'Dodaj zdjęcie kota';

  @override
  String get selectedPhotoSemantic => 'Wybrane zdjęcie kota';

  @override
  String get changePhotoSemantic => 'Zmień zdjęcie';

  @override
  String get removePhotoSemantic => 'Usuń zdjęcie';

  @override
  String get memoriesTitle => 'Wspomnienia';

  @override
  String get memoriesSubtitle => 'Archiwum małych chwil z Twojego życia.';

  @override
  String get memoriesFilterAll => 'Wszystkie';

  @override
  String get memoriesEmptyTitle => 'Brak wspomnień.';

  @override
  String get memoriesEmptyDesc =>
      'Zacznij zapisywać małe chwile spędzone ze swoimi kotami.';

  @override
  String get memoriesGlobalEmptyTitle => 'Nie masz jeszcze żadnych wspomnień.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Małe chwile spędzone z Twoimi kotami będą gromadzić się tutaj.';

  @override
  String get memoriesGlobalEmptyCta => 'Dodaj pierwsze wspomnienie';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Brak wspomnień dla $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc => 'Zapisz małą chwilę spędzoną razem.';

  @override
  String get memoriesFilterEmptyCta => 'Dodaj wspomnienie';

  @override
  String get memoriesErrorTitle => 'Nie udało się załadować wspomnień';

  @override
  String get memoriesErrorDesc =>
      'Wystąpił błąd podczas ładowania wspomnień. Spróbuj ponownie.';

  @override
  String get memoriesErrorRetry => 'Spróbuj ponownie';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Otwórz wspomnienie zapisane z $catName';
  }

  @override
  String get addMemoryTitle => 'Dodaj wspomnienie';

  @override
  String get addMemorySubtitle => 'Zachowaj drobną chwilę z dzisiaj.';

  @override
  String get editMemoryTitle => 'Edytuj wspomnienie';

  @override
  String get editMemorySubtitle => 'Zaktualizuj to wspomnienie.';

  @override
  String get memoryNoteLabel => 'Notatka';

  @override
  String get memoryNoteHint => 'Co się wydarzyło?';

  @override
  String get memoryNoteHintLong =>
      'Co się dzisiaj wydarzyło? np. Znowu zasnął przy oknie...';

  @override
  String get memoryWhoWith => 'Z kim?';

  @override
  String get memoryPhotoSectionTitle => 'Zdjęcie, które przypomina tę chwilę';

  @override
  String get memoryWhatHappened => 'Co się wydarzyło?';

  @override
  String get memoryCatMoodSection => 'Jego nastrój';

  @override
  String get memoryUserMoodSection => 'Jak się czułeś?';

  @override
  String get memoryWhenSection => 'Kiedy?';

  @override
  String get memorySaved => 'Zapisano ✓';

  @override
  String get memorySelectCat => 'Wybierz kota';

  @override
  String get memoryCatRequired => 'Proszę wybrać kota dla tego wspomnienia.';

  @override
  String get memoryPhotoLabel => 'Zdjęcie';

  @override
  String get memoryCatMoodLabel => 'Nastrój kota';

  @override
  String get memoryUserMoodLabel => 'Twój nastrój';

  @override
  String get memoryDateLabel => 'Data';

  @override
  String get memoryTimeLabel => 'Godzina';

  @override
  String get memoryDetailTitle => 'Szczegóły wspomnienia';

  @override
  String get memoryNotFoundTitle => 'Nie znaleziono wspomnienia';

  @override
  String get memoryNotFoundDesc =>
      'To wspomnienie nie jest już dostępne lub mogło zostać usunięte.';

  @override
  String get memoryMoodSectionTitle => 'Nastrój';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Nastrój kota: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Twój nastrój: $mood';
  }

  @override
  String get catDetailTitle => 'Historia kota';

  @override
  String get catNotFoundTitle => 'Nie znaleziono kota';

  @override
  String get catNotFoundDesc =>
      'Ta historia nie jest już dostępna lub mogła zostać usunięta.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Małe chwile, które razem dzieliliście. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Ta historia zacznie się od pierwszego wspomnienia.';

  @override
  String get catDetailMemoryCountSingle => '1 mała chwila tutaj.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count małych chwil tutaj.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Wspomnienia';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapisanego wspomnienia',
      many: '$count zapisanych wspomnień',
      few: '$count zapisane wspomnienia',
      one: '1 zapisane wspomnienie',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'Ta historia dopiero się zaczyna.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Możesz tutaj zapisać pierwszą małą chwilę spędzoną z tym kotem.';

  @override
  String get catDetailEmptyMemoriesCta => 'Dodaj pierwsze wspomnienie';

  @override
  String get catDetailActionAddMemory => 'Dodaj wspomnienie';

  @override
  String get catDetailNoteTitle => 'Notatka';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Zdjęcie kota $name';
  }

  @override
  String get catDetailBackSemantic => 'Wróć ze szczegółów kota';

  @override
  String get catDetailDeleteSemantic => 'Usuń kota';

  @override
  String get catDetailEditSemantic => 'Edytuj kota';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGreetingPrefix => 'Cześć';

  @override
  String get profileDefaultTitle => 'Twoja Historia';

  @override
  String get profileSubtitle => 'To Twoja osobista przestrzeń w Meowoirs.';

  @override
  String get profileEditButton => 'Edytuj Profil';

  @override
  String get profileEditDialogTitle => 'Edytuj Profil';

  @override
  String get profileNicknameLabel => 'Pseudonim';

  @override
  String get profileNicknameHint => 'np. Luna';

  @override
  String get profileSelectAvatar => 'Wybierz Awatar';

  @override
  String get profileSave => 'Zapisz';

  @override
  String get profileCancel => 'Anuluj';

  @override
  String get favoriteCatTitle => 'Ulubiony kot';

  @override
  String get favoriteCatChange => 'Zmień ulubionego kota';

  @override
  String get favoriteCatSelect => 'Wybierz ulubionego kota';

  @override
  String get favoriteCatEmptyTitle => 'Nie masz jeszcze ulubionego kota.';

  @override
  String get favoriteCatEmptyCta => 'Dodaj Pierwszego Kota';

  @override
  String get favoriteCatNoneSelected => 'Nie wybrano jeszcze ulubionego kota.';

  @override
  String get favoriteCatDialogTitle => 'Wybierz Ulubionego Kota';

  @override
  String get myStoryTitle => 'Moja historia';

  @override
  String get myStorySubtitle =>
      'Małe chwile zebrane między Tobą a Twoimi kotami.';

  @override
  String get myStoryViewAll => 'Zobacz Całą Historię';

  @override
  String get myStoryYourStory => 'Twoje Meowoirs';

  @override
  String get myStoryCatsSection => 'Twoje koty';

  @override
  String get myStorySeeAll => 'Zobacz wszystkie';

  @override
  String get myStoryMostRememberedTitle => 'Najczęściej wspominany';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapisanego wspomnienia',
      many: '$count zapisanych wspomnień',
      few: '$count zapisane wspomnienia',
      one: '1 zapisane wspomnienie',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Ostatnia chwila';

  @override
  String get myStoryBeginningTitle => 'Twoja pierwsza chwila w Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Twoja historia zacznie się tutaj.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Małe chwile dzielone z Twoimi kotami z czasem zamienią się w Twoją własną historię.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Dodaj pierwsze wspomnienie';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Dodaj pierwszego kota';

  @override
  String get myStoryPartialEmptyTitle =>
      'Nie ma jeszcze wspomnień do opowiedzenia.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Twoje koty już tu są. Zapisz pierwszą małą chwilę spędzoną razem.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Dodaj pierwsze wspomnienie';

  @override
  String get myStoryErrorTitle => 'Nie udało się załadować historii';

  @override
  String get myStoryErrorDesc =>
      'Wystąpił problem podczas ładowania Twojej historii.';

  @override
  String get myStoryErrorRetry => 'Spróbuj ponownie';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, najczęściej wspominany kot. $count wspomnień.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Twoja pierwsza chwila w Meowoirs: $date';
  }

  @override
  String get statCats => 'Koty';

  @override
  String get statMemories => 'Chwile';

  @override
  String get statHome => 'Dom';

  @override
  String get statStreet => 'Ulica';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsPrivacyLegal => 'Prywatność i kwestie prawne';

  @override
  String get settingsPrivacyPolicy => 'Polityka Prywatności';

  @override
  String get settingsTermsOfService => 'Warunki Korzystania';

  @override
  String get settingsAdPrivacy => 'Prywatność Reklam';

  @override
  String get privacyPendingTitle => 'Informacja';

  @override
  String get privacyPendingDesc =>
      'Nasza polityka prywatności i warunki będą wkrótce dostępne online.';

  @override
  String get umpNotRequired =>
      'Opcje prywatności reklam nie są wymagane w Twoim regionie.';

  @override
  String get umpPrivacySubtitle =>
      'Zarządzaj preferencjami i uprawnieniami reklamowymi';

  @override
  String get settingsLanguage => 'Język Aplikacji';

  @override
  String get settingsAppLanguage => 'Język aplikacji';

  @override
  String get settingsReachUs => 'Skontaktuj się z Nami';

  @override
  String get reachUsThankYouTitle => 'Dziękujemy za korzystanie z Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'Cieszymy się, że każda mała chwila staje się z Tobą historią.';

  @override
  String get reachUsActionSuggestion => 'Wyślij Sugestię';

  @override
  String get reachUsActionBug => 'Zgłoś Błąd';

  @override
  String get reachUsActionContact => 'Napisz do Nas';

  @override
  String get reachUsNoEmailApp =>
      'Nie znaleziono aplikacji pocztowej na tym urządzeniu.';

  @override
  String get settingsApp => 'Aplikacja';

  @override
  String versionFormat(String version) {
    return 'Wersja $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Wersja $version (Kompilacja $build)';
  }

  @override
  String get actionEdit => 'Edytuj';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionSave => 'Zapisz';

  @override
  String get actionSaveChanges => 'Zapisz zmiany';

  @override
  String get actionBack => 'Wstecz';

  @override
  String get actionRetry => 'Ponów';

  @override
  String get loading => 'Ładowanie...';

  @override
  String get deleteCatTitle => 'Czy na pewno chcesz usunąć tego kota?';

  @override
  String get deleteCatMessage =>
      'Profil kota zostanie usunięty. Zapisane wspomnienia zostaną zachowane.';

  @override
  String get deleteMemoryTitle => 'Czy na pewno chcesz usunąć to wspomnienie?';

  @override
  String get deleteMemoryMessage => 'To wspomnienie zostanie trwale usunięte.';

  @override
  String get errorGenericOperation =>
      'Wystąpił błąd podczas operacji. Spróbuj ponownie.';

  @override
  String get catSaveError =>
      'Wystąpił błąd podczas zapisywania kota. Spróbuj ponownie.';

  @override
  String get memorySaveError =>
      'Wystąpił błąd podczas zapisywania wspomnienia. Spróbuj ponownie.';

  @override
  String get catDeleteError =>
      'Wystąpił błąd podczas usuwania kota. Spróbuj ponownie.';

  @override
  String get memoryDeleteError =>
      'Wystąpił błąd podczas usuwania wspomnienia. Spróbuj ponownie.';

  @override
  String get photoLoadFailed => 'Nie udało się załadować zdjęcia';

  @override
  String get legalViewOnline => 'Zobacz online';

  @override
  String get legalDocumentClose => 'Zamknij';

  @override
  String get legalDataDeletion => 'Dane i usuwanie';

  @override
  String get legalThirdParty => 'Usługi podmiotów trzecich';

  @override
  String get legalAdvertisingConsent => 'Reklamy i zgoda';

  @override
  String get legalDisclaimer => 'Nota prawna';

  @override
  String get legalDocumentLoadError => 'Nie udało się załadować dokumentu.';

  @override
  String get legalDocumentRetry => 'Spróbuj ponownie';

  @override
  String get onboardingSkip => 'POMIŃ';

  @override
  String get onboardingContinue => 'Kontynuuj →';

  @override
  String get onboardingStep1Chap => 'TOM I — ROZDZIAŁ 01';

  @override
  String get onboardingStep1Badge => 'PORANNE ŚWIATŁO';

  @override
  String get onboardingStep1Quote => '«Jak cichy szept...»';

  @override
  String get onboardingStep1Intro => 'NOTATKA WSTĘPNA';

  @override
  String get onboardingStep1IntroSub => 'OTWARCIE';

  @override
  String get onboardingStep1Title => 'Każdy kot ma swoją historię.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs to Twoja osobista przestrzeń na małe chwile, zdjęcia i historie dzielone z kotami.';

  @override
  String get onboardingStep1FeatureTitle => 'Stwórz własne archiwum';

  @override
  String get onboardingStep1FeatureDesc =>
      'Buduj własne archiwum wspomnień ze zdjęciami, notatkami i drobnymi chwilami.';

  @override
  String get onboardingStep1Footer1 => 'ARCHIWUM MEOWOIRS';

  @override
  String get onboardingStep1Footer2 => 'PIERWSZA STRONA';

  @override
  String get onboardingStep2Chap => 'ROZDZIAŁ II — FRAGMENTY DZIENNIKA';

  @override
  String get onboardingStep2Title => 'Zachowaj małe chwile.';

  @override
  String get onboardingStep2Subtitle =>
      'Zdjęcie, kilka słów i emocja tamtej chwili.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Poranny sen';

  @override
  String get onboardingStep2Date => '14 października';

  @override
  String get onboardingStep2Mood => 'Spokojny';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs zamienia zwykłe chwile w małe opowieści, których nie chcesz zapomnieć.';

  @override
  String get onboardingStep2Footer1 => 'OSOBISTE ARCHIWUM';

  @override
  String get onboardingStep2Footer2 => 'MAŁE CHWILE';

  @override
  String get onboardingStep3Chap => 'ROZDZIAŁ III — W TWOJEJ OPOWIEŚCI';

  @override
  String get onboardingStep3Title => 'Każdy kot może być w Twojej historii.';

  @override
  String get onboardingStep3Desc =>
      'Od kota w domu po przyjaciela spotkanego na ulicy, zachowaj małe chwile, które dotykają Twojego życia.';

  @override
  String get onboardingStep3HomeBadge => 'W DOMU';

  @override
  String get onboardingStep3HomeTitle => 'Historia naszego domu';

  @override
  String get onboardingStep3StreetBadge => 'HISTORIA Z ULICY';

  @override
  String get onboardingStep3StreetTitle => 'Duch ulicy';

  @override
  String get onboardingStep3StreetSubtitle =>
      'Oliwek — Stary przyjaciel z sąsiedztwa';

  @override
  String get onboardingStep3FeatureTitle => 'W domu lub na ulicy';

  @override
  String get onboardingStep3FeatureDesc =>
      'Włącz do swojej historii koty mieszkające w domu i te spotkane na ulicy.';

  @override
  String get onboardingStep3Footer1 => 'ARCHIWUM MEOWOIRS';

  @override
  String get onboardingStep3Footer2 => 'KAŻDY KOT';

  @override
  String get onboardingStep4Chap => 'ROZDZIAŁ IV • PRYWATNOŚĆ I ZAUFANIE';

  @override
  String get onboardingStep4Title => 'Twoja historia należy do Ciebie.';

  @override
  String get onboardingStep4Desc =>
      'Twoje wspomnienia i zdjęcia pozostają na Twoim urządzeniu. Meowoirs nie przechowuje ich na swoich serwerach i nie wymaga konta ani synchronizacji w chmurze.';

  @override
  String get onboardingStep4FeatureTitle => 'Zostaje na urządzeniu';

  @override
  String get onboardingStep4FeatureDesc =>
      'Profile Twoich kotów, zdjęcia, notatki i wspomnienia są przechowywane lokalnie na urządzeniu.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Przeczytałem(-am) i akceptuję Politykę Prywatności.';

  @override
  String get onboardingStep4PrivacyLink => 'Politykę Prywatności';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Przeczytałem(-am) i akceptuję Warunki Korzystania.';

  @override
  String get onboardingStep4TermsLink => 'Warunki Korzystania';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Przeczytałem(-am) i akceptuję Politykę Prywatności oraz Warunki Korzystania.';

  @override
  String get onboardingStep4Start => 'Uruchom Meowoirs →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • OSOBISTE ARCHIWUM';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Ciepły rudy kot';

  @override
  String get avatarDescSageCat => 'Spokojny szałwiowy kot';

  @override
  String get avatarDescLavenderCat => 'Marzycielski lawendowy kot';

  @override
  String get avatarDescCuriousCat => 'Ciekawski kot';

  @override
  String get avatarDescCozyCat => 'Przytulny śpiący kot';

  @override
  String get avatarDescGentlePaw => 'Łagodny ślad łapki';

  @override
  String get avatarDescStarGazer => 'Kot patrzący w gwiazdy';

  @override
  String get avatarDescBookCat => 'Kot czytelnik';

  @override
  String get avatarDescSunlitCat => 'Kot wygrzewający się w słońcu';

  @override
  String get avatarDescWhiskerHeart => 'Wąsate serduszko';

  @override
  String get debugPanelUnlocked => 'Panel programisty odblokowany';

  @override
  String get debugOnboardingCompleted => 'Wprowadzenie ukończone';

  @override
  String get debugAcceptedLegalVersion => 'Zaakceptowana wersja prawna';

  @override
  String get debugResetOnboarding => 'PROGRAMISTA: ZRESETUJ WPROWADZENIE';

  @override
  String get debugOnboardingResetToast => 'Status wprowadzenia zresetowany';

  @override
  String get profileNicknamePlaceholder => 'np. Luna';

  @override
  String get favoriteCatSectionTitle => 'Ulubiony Kot';

  @override
  String get favoriteCatChangeButton => 'Zmień Ulubionego Kota';

  @override
  String get favoriteCatSelectButton => 'Wybierz Ulubionego Kota';

  @override
  String get myStorySectionTitle => 'Moja Historia';

  @override
  String get profileSettingsButton => 'Ustawienia';

  @override
  String get tooltipBack => 'Wróć';

  @override
  String get semanticsSelected => 'wybrano';

  @override
  String get semanticsNotSelected => 'nie wybrano';

  @override
  String get moodHappy => 'Szczęśliwy';

  @override
  String get moodCurious => 'Ciekawski';

  @override
  String get moodSleepy => 'Senny';

  @override
  String get moodPlayful => 'Skory do zabawy';

  @override
  String get moodCalm => 'Spokojny';

  @override
  String get moodAffectionate => 'Czuły';

  @override
  String get moodPeaceful => 'Spokojny';

  @override
  String get moodNostalgic => 'Tęskny';

  @override
  String get moodJoyful => 'Radosny';

  @override
  String get moodEmotional => 'Wzruszony';

  @override
  String addMemorySelectDate(String date) {
    return 'Wybierz datę: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Dodaj kota';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Wspomnienie $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Małe chwile, które dzielisz ze swoimi kotami, z czasem staną się Twoją własną historią.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Twoje koty już tu są. Zachowaj pierwszą małą chwilę, którą z nimi dzielisz.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zachowanej $count małej chwili',
      many: 'zachowanych $count małych chwil',
      few: 'zachowane $count małe chwile',
      one: 'zachowaną 1 małą chwilę',
    );
    return '$catName ma tutaj $_temp0.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Zebrano $memoriesCount małych chwil z $catsCount przyjaciółmi. Ciepłe chwile w domu i małe historie z ulicy razem.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Zebrano $memoriesCount małych chwil z $catsCount kotami. Z czasem te chwile tworzą Twoją historię Meowoirs.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Polityka prywatności';

  @override
  String get legalTitleTermsOfService => 'Warunki korzystania z usługi';

  @override
  String get legalTitleDataDeletion => 'Polityka usuwania danych';

  @override
  String get legalTitleThirdPartyServices => 'Usługi podmiotów trzecich';

  @override
  String get legalTitleAdvertisingAndConsent => 'Reklamy i zgoda';

  @override
  String get legalTitleLegalDisclaimer => 'Nota prawna';

  @override
  String get memoriesViewMenuLabel => 'Widok';

  @override
  String get memoriesViewMenuSemantic => 'Opcje widoku';

  @override
  String get memoriesViewModeTiles => 'Kafelki';

  @override
  String get memoriesViewModeLargeIcons => 'Duże ikony';

  @override
  String get memoriesViewModeSmallIcons => 'Małe ikony';

  @override
  String get memoriesViewModeList => 'Lista';

  @override
  String get memoriesViewModeContent => 'Zawartość';

  @override
  String get profileTryOtherAppsTitle => 'Wypróbuj nasze inne aplikacje';

  @override
  String get profileTryOtherAppsSubtitle =>
      'Odkryj więcej aplikacji od LIMANEX';

  @override
  String get profileComingSoonTitle => 'Wkrótce';

  @override
  String get profileComingSoonSubtitle => 'Zobacz nadchodzące funkcje';

  @override
  String get limanexAppsPageTitle => 'Wypróbuj nasze inne aplikacje';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Stworzone z troską przez LIMANEX. Odkryj inne przemyślane aplikacje naszego studia.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organizuj dokumenty medyczne, śledź wizyty i zarządzaj codziennymi przypomnieniami o lekach prywatnie na swoim urządzeniu.';

  @override
  String get vitaCaseCtaExplore => 'Poznaj VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Nie udało się otworzyć linku do sklepu na tym urządzeniu.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'Podgląd VitaCase';

  @override
  String get comingSoonPageTitle => 'Wkrótce';

  @override
  String get comingSoonHeaderIntro =>
      'Nadchodzą nowe, ekscytujące funkcje, które uczynią Meowoirs jeszcze bardziej wyjątkowym!';

  @override
  String get comingSoonFeature1Title => 'Kolaż wspomnień';

  @override
  String get comingSoonFeature1Desc =>
      'Twórz, edytuj, zapisuj, otwieraj ponownie, usuwaj i eksportuj piękne kolaże wspomnień z 2–6 zdjęć i trzech szablonów, z opcjonalnym tytułem, datą i przypisaniem kota.';

  @override
  String get comingSoonFeature2Title => 'Oś czasu kota';

  @override
  String get comingSoonFeature2Desc =>
      'Połącz wspomnienia kota w porządku chronologicznym z nawigacją po datach, pierwszymi spotkaniami i ważnymi chwilami.';

  @override
  String get comingSoonFeature3Title => 'Tego dnia';

  @override
  String get comingSoonFeature3Desc =>
      'Odkryj na nowo wspomnienia zapisane tego samego dnia w poprzednich latach, przywracając dawne zdjęcia i wyjątkowe chwile.';

  @override
  String get comingSoonFeature4Title => 'Nasza historia';

  @override
  String get comingSoonFeature4Desc =>
      'Osobista strona historii zawierająca datę poznania kota, ważne kamienie milowe, wybrane zdjęcia i szczególne wspomnienia.';

  @override
  String get comingSoonFeature5Title => 'Przypomnienia o wspomnieniach';

  @override
  String get comingSoonFeature5Desc =>
      'Opcjonalne przypomnienia lokalne, ustawienia preferencji i nienachalne powiadomienia pozwalające wracać do ważnych wspomnień.';

  @override
  String get comingSoonFeature6Title => 'Ulepszenia archiwum';

  @override
  String get comingSoonFeature6Desc =>
      'Ulepszone wyszukiwanie wspomnień, filtry dat i kotów, ulubione oraz szybsze przeglądanie archiwum.';

  @override
  String get comingSoonFeature7Title => 'Projekty wspomnień do udostępniania';

  @override
  String get comingSoonFeature7Desc =>
      'Więcej układów kolaży, dodatkowe motywy wizualne i formaty eksportu w stylu relacji do udostępniania wybranych wspomnień.';

  @override
  String get comingSoonFeature8Title => 'Narzędzia archiwum osobistego';

  @override
  String get comingSoonFeature8Desc =>
      'Lokalne opcje eksportu i przywracania archiwum, lepsza integralność plików, zarządzanie pamięcią i ochrona przed utratą danych.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Przeczytałem(-am) i akceptuję Politykę prywatności.';

  @override
  String get legalConsentExitApp => 'Zamknij aplikację';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Wersja prawna $version · Obowiązuje od $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Zaktualizowaliśmy naszą Politykę prywatności i Warunki korzystania z usługi. Zapoznaj się ze zaktualizowanymi dokumentami i zaakceptuj je, aby dalej korzystać z Meowoirs.';

  @override
  String get legalConsentGateTitle =>
      'Zaktualizowana Polityka prywatności i Warunki';

  @override
  String get legalConsentReadDocumentHint => 'Dotknij, aby przeczytać';

  @override
  String get legalConsentDeclinedNotice =>
      'Akceptacja obu dokumentów jest wymagana do korzystania z Meowoirs.';

  @override
  String get legalConsentReviewSectionTitle =>
      'Przejrzyj zaktualizowane dokumenty';

  @override
  String get legalConsentAcceptContinue => 'Zaakceptuj i kontynuuj';

  @override
  String get legalConsentTermsCheckbox =>
      'Przeczytałem(-am) i akceptuję Warunki korzystania z usługi.';

  @override
  String get legalTitleKvkkNotice => 'Informacja o prywatności KVKK (turecki)';

  @override
  String get legalTitleGdprNotice =>
      'Informacja o prywatności RODO (UE / EOG / UK)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Wersja prawna $version · Data wejścia w życie: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Wróć do Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Dziękujemy za wsparcie. Funkcje Premium są aktywne na tym urządzeniu.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium jest aktywne';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Korzystaj z Meowoirs bez banerów i reklam pełnoekranowych w trakcie aktywnej subskrypcji.';

  @override
  String get premiumBenefitAdFreeTitle => 'Brak reklam';

  @override
  String get premiumBenefitCollageDesc =>
      'Uzyskaj natychmiastowy dostęp, gdy nadchodząca funkcja kolażu wspomnień pojawi się w Meowoirs.';

  @override
  String get premiumBenefitCollageTitle => 'Kolaż wspomnień (Wkrótce)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Odblokuj obecne i przyszłe możliwości Premium zaraz po ich udostępnieniu.';

  @override
  String get premiumBenefitImmediateTitle => 'Natychmiastowy dostęp Premium';

  @override
  String get premiumBenefitsTitle => 'Co daje Premium';

  @override
  String get premiumBillingMonthly => 'Rozliczany co miesiąc';

  @override
  String get premiumBillingSixMonths => 'Rozliczany co 6 miesięcy';

  @override
  String get premiumBillingThreeMonths => 'Rozliczany co 3 miesiące';

  @override
  String get premiumChoosePlanTitle => 'Wybierz plan';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Wypróbuj $days dni za darmo';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Kontynuuj • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Subskrybuj';

  @override
  String get premiumEntrySubtitle =>
      'Brak reklam i nadchodzące funkcje Premium';

  @override
  String get premiumHeroPill => 'Każdy kot zasługuje na spokojną przystań';

  @override
  String get premiumHeroSubtitle =>
      'Wesprzyj Meowoirs, zyskując dziennik bez reklam i natychmiastowy dostęp do funkcji Premium.';

  @override
  String get premiumHeroTitle => 'Zachowuj wspomnienia bez przerw';

  @override
  String get premiumManageSubscription => 'Zarządzaj subskrypcją';

  @override
  String get premiumOfferingsLoading =>
      'Ładowanie planów subskrypcji ze sklepu...';

  @override
  String get premiumOfferingsUnavailable =>
      'Plany subskrypcji sklepu są obecnie niedostępne na tym urządzeniu.';

  @override
  String get premiumPlanMonthly => 'Miesięczny';

  @override
  String get premiumPlanSixMonths => '6 miesięcy';

  @override
  String get premiumPlanThreeMonths => '3 miesiące';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Masz już aktywną subskrypcję. Status został odświeżony.';

  @override
  String get premiumPurchaseCancelled => 'Zakup anulowany. Nie pobrano opłaty.';

  @override
  String get premiumPurchaseFailed =>
      'Nie udało się teraz sfinalizować zakupu. Spróbuj ponownie.';

  @override
  String get premiumPurchaseInProgress =>
      'Trwa już inna operacja zakupu lub przywracania.';

  @override
  String get premiumPurchaseNetworkError =>
      'Błąd sieci podczas łączenia ze sklepem. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get premiumPurchasePending =>
      'Zakup oczekuje na potwierdzenie ze sklepu. Premium włączy się automatycznie po zakończeniu.';

  @override
  String get premiumPurchaseSuccess =>
      'Witamy w Meowoirs Premium! Twoja subskrypcja jest aktywna.';

  @override
  String get premiumRenewalNotice =>
      'Subskrypcje odnawiają się automatycznie, chyba że zostaną anulowane przed odnowieniem w ustawieniach konta sklepu zgodnie z jego zasadami.';

  @override
  String get premiumRestoreEmpty =>
      'Nie znaleziono aktywnej subskrypcji Premium dla tego konta sklepu.';

  @override
  String get premiumRestoreFailed =>
      'Nie można teraz przywrócić zakupów. Spróbuj ponownie.';

  @override
  String get premiumRestorePurchases => 'Przywróć zakupy';

  @override
  String get premiumRestoreSuccess =>
      'Subskrypcja Meowoirs Premium została przywrócona.';

  @override
  String get premiumTransparencyNotice =>
      'Twoje koty, wspomnienia, notatki i zdjęcia zawsze pozostają lokalnie na urządzeniu. Zakończenie subskrypcji nigdy nie usuwa zapisanych treści.';

  @override
  String premiumTrialBadge(int days) {
    return '$days dni za darmo';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Zawiera $days-dniowy bezpłatny okres próbny dla uprawnionych kont, następnie $price za okres rozliczeniowy.';
  }

  @override
  String get premiumActiveThanks =>
      'Dziękujemy za wsparcie w ramach Meowoirs Support Pack! ❤️';

  @override
  String get premiumActiveDescription =>
      'Dziękujemy, że pomagasz nam przechowywać historie Twoich kotów. Twoje korzyści Premium są już aktywne.';

  @override
  String get premiumActiveBenefitsTitle => 'Twoje korzyści Premium';

  @override
  String get premiumActiveBenefitAdFree => 'Korzystanie bez reklam';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Natychmiastowy dostęp do funkcji Premium';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Dostęp do nowych funkcji Premium zaraz po ich premierze';

  @override
  String get premiumMembershipTitle => 'Szczegóły subskrypcji';

  @override
  String get premiumDetailPlan => 'Plan subskrypcji';

  @override
  String get premiumDetailStatus => 'Status subskrypcji';

  @override
  String get premiumDetailNextRenewal => 'Data następnego odnowienia';

  @override
  String get premiumDetailAccessUntil => 'Dostęp do';

  @override
  String get premiumDetailRenewalPrice => 'Cena odnowienia';

  @override
  String get premiumStatusActiveRenewing =>
      'Aktywna · Odnawia się automatycznie';

  @override
  String get premiumStatusTrial =>
      'Bezpłatny okres próbny · Odnawia się automatycznie';

  @override
  String get premiumStatusCancelled =>
      'Anulowana · Aktywna do daty zakończenia';

  @override
  String get premiumStatusNonRenewing =>
      'Aktywna · Nie odnowi się automatycznie';

  @override
  String get premiumStatusBillingIssue =>
      'Problem z płatnością · Sprawdź metodę płatności';

  @override
  String get premiumDetailsPartial =>
      'Niektóre szczegóły subskrypcji są teraz niedostępne w sklepie. Stuknij Zarządzaj subskrypcją, aby zobaczyć aktualne informacje.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Subskrypcja odnawia się automatycznie w każdym okresie rozliczeniowym, dopóki jej nie anulujesz. Płatność jest pobierana z Twojego konta Google Play. Subskrypcją możesz w każdej chwili zarządzać lub ją anulować w ustawieniach Google Play.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return '$days-dniowy bezpłatny okres próbny: w trakcie okresu próbnego nie pobieramy opłat. Pierwsza płatność ($price) zostanie pobrana z konta sklepu po zakończeniu okresu próbnego. Następnie subskrypcja odnawia się $period za $price, dopóki jej nie anulujesz.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'co miesiąc';

  @override
  String get premiumRenewalPeriodThreeMonths => 'co 3 miesiące';

  @override
  String get premiumRenewalPeriodSixMonths => 'co 6 miesięcy';

  @override
  String get diagnosticsConsentCheckbox =>
      'Zezwalam na opcjonalne wysyłanie raportów technicznych o błędach i awariach, aby pomóc poprawić stabilność aplikacji. Ta preferencja jest opcjonalna i można ją zmienić w dowolnym momencie.';

  @override
  String get settingsDiagnosticsSectionTitle =>
      'Diagnostyka i Raporty o Awariach';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Opcjonalne Raporty Techniczne o Błędach i Awariach';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Wysyła wyłącznie techniczne raporty o awariach i błędach, aby poprawić stabilność aplikacji; Twoje koty, wspomnienia i zdjęcia nigdy nie są udostępniane. Możesz to wyłączyć w dowolnym momencie.';

  @override
  String get collageTitle => 'Kolaż';

  @override
  String get collageCreate => 'Utwórz kolaż';

  @override
  String get collageMyCollages => 'Moje kolaże';

  @override
  String get collageChooseTemplate => 'Wybierz szablon';

  @override
  String get collageChoosePhotos => 'Wybierz zdjęcia';

  @override
  String get collageSelectFromMemories => 'Wybierz ze wspomnień';

  @override
  String get collageSelectedPhotos => 'Wybrane zdjęcia';

  @override
  String get collageReplacePhoto => 'Zastąp zdjęcie';

  @override
  String get collageRemovePhoto => 'Usuń zdjęcie';

  @override
  String get collageReorderPhotos => 'Zmień kolejność zdjęć';

  @override
  String get collagePreview => 'Podgląd';

  @override
  String get collageSave => 'Zapisz kolaż';

  @override
  String get collageExportPng => 'Eksportuj PNG';

  @override
  String get collageShare => 'Udostępnij kolaż';

  @override
  String get collageSaveToGallery => 'Zapisz w galerii';

  @override
  String get collageDelete => 'Usuń kolaż';

  @override
  String get collageEmptyArchive => 'Puste archiwum';

  @override
  String get collagePremiumEarlyAccess => 'Wczesny dostęp Premium';

  @override
  String get collageComingSoon => 'Wkrótce';

  @override
  String get collagePermissionDenied => 'Odmowa uprawnień';

  @override
  String get collageExportFailed => 'Eksport nie powiódł się';

  @override
  String get collageSharingFailed => 'Udostępnianie nie powiodło się';

  @override
  String get collageGallerySaveFailed => 'Zapis do galerii nie powiódł się';

  @override
  String get collageRetry => 'Spróbuj ponownie';

  @override
  String get collageUnsavedChanges => 'Niezapisane zmiany';

  @override
  String get collageDiscardChanges => 'Odrzuć zmiany';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Twoje zapisane kolaże wspomnień z kotem pojawią się tutaj.';

  @override
  String get collageDeleteConfirmTitle => 'Usunąć kolaż?';

  @override
  String get collageDeleteConfirmMessage =>
      'Spowoduje to usunięcie zapisanego kolażu z Meowoirs. Oryginalne zdjęcia w galerii i wspomnienia nie zostaną usunięte.';

  @override
  String get collageUnsavedChangesMessage =>
      'Masz niezapisane zmiany w kolażu. Odrzucić je i wyjść?';

  @override
  String get collageKeepEditing => 'Kontynuuj edycję';

  @override
  String get collageSavedSuccess => 'Kolaż zapisany';

  @override
  String get collageExportSuccess => 'PNG wyeksportowany';

  @override
  String get collageGallerySaveSuccess => 'Zapisano w galerii';

  @override
  String get collageShareSuccess => 'Gotowe do udostępnienia';

  @override
  String get collageComingSoonDescription =>
      'Kolaż wspomnień pojawi się wkrótce. Twoje wspomnienia i zdjęcia pozostają bezpieczne na urządzeniu.';

  @override
  String get collageEarlyAccessDescription =>
      'Odblokuj Kolaż wspomnień teraz dzięki Meowoirs Premium lub poczekaj na bezpłatny dostęp.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Bezpłatnie dla wszystkich za $days dni';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Bezpłatnie dla wszystkich za $hours godz.';
  }

  @override
  String get collageUnlockWithPremium => 'Odblokuj z Premium';

  @override
  String get collageEntitlementLoading => 'Sprawdzanie statusu subskrypcji...';

  @override
  String get collageEntitlementError =>
      'Nie udało się teraz zweryfikować subskrypcji. Zapisane kolaże pozostają bezpieczne.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'Wczesny dostęp jest obecnie zablokowany. Nadal możesz przeglądać, udostępniać i zapisywać istniejące kolaże.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max zdjęć';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Wybierz od $min do $max zdjęć dla tego szablonu.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count wybrane(-ych) zdjęcie(-ć) nie mieści się w tym szablonie i pozostaje na liście wyboru.';
  }

  @override
  String get collageFromDeviceGallery => 'Galeria urządzenia';

  @override
  String get collageNoMemoryPhotos => 'Brak dostępnych zdjęć ze wspomnień.';

  @override
  String get collageBrokenPhotoNotice =>
      'Niektóre pliki zdjęć nie są już dostępne na tym urządzeniu.';

  @override
  String get collageSlotTapHint =>
      'Dotknij miejsca na zdjęcie, aby je zastąpić lub usunąć.';

  @override
  String get collageMoveLeft => 'Przesuń wcześniej';

  @override
  String get collageMoveRight => 'Przesuń później';

  @override
  String get collageOpen => 'Otwórz';

  @override
  String get collageEdit => 'Edytuj';

  @override
  String get collageConfirm => 'Potwierdź';

  @override
  String get collageCancel => 'Anuluj';

  @override
  String get collageTemplateClassicGrid => 'Klasyczna siatka';

  @override
  String get collageTemplateTwoPhoto => '2 zdjęcia';

  @override
  String get collageTemplateThreePhoto => '3 zdjęcia';

  @override
  String get collageTemplateFourPhotoGrid => 'Siatka 4 zdjęć';

  @override
  String get collageTemplateFivePhoto => '5 zdjęć';

  @override
  String get collageTemplateSixPhoto => '6 zdjęć';

  @override
  String get collageTemplateVerticalStory => 'Pionowa relacja';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Tablica wspomnień';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle => 'Twórz własne kolaże ze swoich zdjęć.';

  @override
  String get profileCollageLaunchPending =>
      '90-dniowy okres wczesnego dostępu rozpocznie się w dniu premiery.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Za darmo dla wszystkich za ${days}d ${hours}g ${minutes}m';
  }

  @override
  String get collageUnlocksInTitle => 'KOLAŻ ODBLOKUJE SIĘ ZA';

  @override
  String get collageCountdownDaysLabel => 'DNI';

  @override
  String get collageCountdownHoursLabel => 'GODZ';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'Publiczne odliczanie jeszcze się nie rozpoczęło. Ruszy po ogłoszeniu oficjalnej premiery lub odblokuj od razu z Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Odblokowanie w Twoim czasie lokalnym: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Przykładowy podgląd';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Przejrzyj wszystkie 9 szablonów z przykładowymi układami przed utworzeniem własnego kolażu.';

  @override
  String get collagePreviewModeBadge => 'Tryb podglądu';

  @override
  String get collageAccessUnlockedTitle => 'Dostęp do kolażu odblokowany';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage jest teraz darmowy dla wszystkich. Eksporty z darmowych kont zawierają oznaczenie MEOWOIRS.';

  @override
  String get collageBrandingSettingTitle => 'Oznaczenie na kolażu';

  @override
  String get collageBrandingShow => 'Pokaż oznaczenie';

  @override
  String get collageBrandingHide => 'Ukryj oznaczenie';

  @override
  String get collageBrandingPremiumDesc =>
      'Wybierz, czy eksportowane kolaże mają zawierać logo i nazwę MEOWOIRS w losowym rogu.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Kolaże eksportowane z darmowych kont zawsze zawierają oznaczenie MEOWOIRS. Przejdź na Premium, aby je ukryć.';

  @override
  String get settingsCollageSectionTitle => 'Kolaż';

  @override
  String get collageUiCanvas => 'Kanwa';

  @override
  String get collageUiLayout => 'Układ';

  @override
  String get collageUiPhotos => 'Zdjęcia';

  @override
  String get collageUiText => 'Tekst';

  @override
  String get collageUiStickers => 'Naklejki';

  @override
  String get collageUiBorder => 'Obramowanie';

  @override
  String get collageUiPreview => 'Podgląd';

  @override
  String get collageUiUndo => 'Cofnij';

  @override
  String get collageUiRedo => 'Ponów';

  @override
  String get collageUiSave => 'Zapisz';

  @override
  String get collageUiExport => 'Eksportuj';

  @override
  String get collageUiDuplicate => 'Duplikuj';

  @override
  String get collageUiFront => 'Na wierzch';

  @override
  String get collageUiForward => 'Do przodu';

  @override
  String get collageUiBackward => 'Do tyłu';

  @override
  String get collageUiBack => 'Wstecz';

  @override
  String get collageUiDelete => 'Usuń';

  @override
  String get collageUiBlendMode => 'Tryb mieszania';

  @override
  String get collageUiAddPhotos => 'Dodaj zdjęcia';

  @override
  String get collageUiMemories => 'Wspomnienia';

  @override
  String get collageUiReplace => 'Zamień';

  @override
  String get collageUiSwap => 'Przełącz';

  @override
  String get collageUiRemove => 'Usuń warstwę';

  @override
  String get collageUiCover => 'Wypełnij';

  @override
  String get collageUiContain => 'Dopasuj';

  @override
  String get collageUiFill => 'Rozciągnij';

  @override
  String get collageUiZoom => 'Powiększenie';

  @override
  String get collageUiRotate => 'Obrót';

  @override
  String get collageUiCropTop => 'Przytnij od góry';

  @override
  String get collageUiCropBottom => 'Przytnij od dołu';

  @override
  String get collageUiCropLeft => 'Przytnij z lewej';

  @override
  String get collageUiCropRight => 'Przytnij z prawej';

  @override
  String get collageUiBrightness => 'Jasność';

  @override
  String get collageUiContrast => 'Kontrast';

  @override
  String get collageUiSaturation => 'Nasycenie';

  @override
  String get collageUiWarmth => 'Ciepło';

  @override
  String get collageUiVignette => 'Winieta';

  @override
  String get collageUiAngle => 'Kąt';

  @override
  String get collageUiAddText => 'Dodaj tekst';

  @override
  String get collageUiFont => 'Czcionka';

  @override
  String get collageUiSize => 'Rozmiar';

  @override
  String get collageUiBold => 'Pogrubienie';

  @override
  String get collageUiItalic => 'Kursywa';

  @override
  String get collageUiAlignLeft => 'Do lewej';

  @override
  String get collageUiAlignCenter => 'Wyśrodkuj';

  @override
  String get collageUiAlignRight => 'Do prawej';

  @override
  String get collageUiShadow => 'Cień';

  @override
  String get collageUiOutline => 'Obrys';

  @override
  String get collageUiOutlineColor => 'Kolor obrysu';

  @override
  String get collageUiSolid => 'Jednolity';

  @override
  String get collageUiGradient => 'Gradient';

  @override
  String get collageUiPattern => 'Wzór';

  @override
  String get collageUiImage => 'Obraz';

  @override
  String get collageUiChooseBackgroundPhoto => 'Wybierz zdjęcie tła';

  @override
  String get collageUiClearImage => 'Usuń obraz';

  @override
  String get collageUiCanvasMargin => 'Margines kanwy';

  @override
  String get collageUiPhotoSpacing => 'Odstępy zdjęć';

  @override
  String get collageUiPhotoBorder => 'Obramowanie zdjęć';

  @override
  String get collageUiPhotoBorderColor => 'Kolor obramowania';

  @override
  String get collageUiCornerRadius => 'Promień narożników';

  @override
  String get collageUiEmojiStickers => 'Naklejki emoji';

  @override
  String get collageUiShapes => 'Kształty';

  @override
  String get collageUiShapeColor => 'Kolor kształtu';

  @override
  String get collageUiOverlayBlendMode => 'Tryb mieszania';

  @override
  String get collageUiLayerOrder => 'Kolejność warstw i czynności';

  @override
  String get collageUiTextCardColors => 'Kolory tekstu i karty';

  @override
  String get collageUiTextContentLabel =>
      'Tekst wielojęzyczny (obsługa Unicode)';

  @override
  String get collageUiBackground => 'Tło';

  @override
  String get collageStudioTitle => 'Studio Kolażu';

  @override
  String get collageStudioHeroTitle =>
      'Twoje wspomnienia, pięknie zaaranżowane';

  @override
  String get collageStudioHeroSubtitle =>
      'Odkrywaj wyselekcjonowane style editorial i uczyń je swoimi.';

  @override
  String get collageStudioCreate => 'Utwórz kolaż';

  @override
  String get collageStudioExplore => 'Odkrywaj style';

  @override
  String get collageStudioFeaturedTitle => 'Wyróżnione style';

  @override
  String get collageStudioToolsTitle => 'Narzędzia studia';

  @override
  String get collageStudioCatAll => 'Wszystkie';

  @override
  String get collageStudioCatEditorial => 'Editorial';

  @override
  String get collageStudioCatLuxury => 'Luksusowe';

  @override
  String get collageStudioCatStory => 'Historia';

  @override
  String get collageStudioCatFilm => 'Film';

  @override
  String get collageStudioCatMinimal => 'Minimalistyczne';

  @override
  String get collageStudioCatTravel => 'Podróże';

  @override
  String get collageStudioEditDesign => 'Edytuj ten projekt';

  @override
  String get collageStudioDetailLayout => 'Układ';

  @override
  String get collageStudioDetailStyle => 'Styl';

  @override
  String get collageStudioDetailAbout => 'Informacje';

  @override
  String get collageStudioDetailTechniques => 'Techniki';

  @override
  String get collageStudioSampleNote =>
      'Podglądy używają dołączonych przykładowych zdjęć — Twoje zdjęcia pozostają prywatne.';

  @override
  String get collageStudioGroupPhoto => 'Zdjęcie';

  @override
  String get collageStudioGroupText => 'Tekst';

  @override
  String get collageStudioGroupLayers => 'Warstwy';

  @override
  String get collageStudioGroupBackground => 'Tło';

  @override
  String get collageStudioGroupCreative => 'Kreatywne';

  @override
  String get collageStudioGroupExport => 'Eksportuj';

  @override
  String get collageCountdownSecondsLabel => 'SEKUNDY';

  @override
  String get collageGalleryCountdownTitle => 'Wielkie objawienie';

  @override
  String get collageGalleryFreeDesignBadge => 'DARMOWE';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 projektów można edytować bezpłatnie na zawsze. Premium odblokowuje całą kolekcję.';

  @override
  String get premiumUnlockDialogTitle => 'Odblokuj swoją kreatywność';

  @override
  String get premiumUnlockDialogDescription =>
      'Odblokuj wszystkie projekty kolaży i ciesz się pełnym doświadczeniem twórczym MEOWOIRS.';

  @override
  String get premiumUnlockFeatureTemplates =>
      'Wszystkie premium szablony kolaży.';

  @override
  String get premiumUnlockFeatureLayouts => 'Ekskluzywne kreatywne układy.';

  @override
  String get premiumUnlockFeatureAdFree => 'Doświadczenie bez reklam.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Natychmiastowy dostęp do nowych funkcji.';

  @override
  String get premiumUnlockFeatureBranding =>
      'Premium sterowanie znakiem firmowym.';

  @override
  String get premiumUnlockExploreButton => 'Poznaj Premium';

  @override
  String get premiumUnlockLaterButton => 'Może później';

  @override
  String get premiumUnlockCountdownCaption =>
      'Albo poczekaj — wszystkie projekty odblokują się za darmo za:';

  @override
  String get premiumStorekitPreviewBadge =>
      'Podgląd StoreKit — ceny są wartościami testowymi symulatora; zakupy są wyłączone w tej wersji podglądowej.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Wersja podglądowa: zakupy są wyłączone. Subskrypcja działa w wersji z App Store.';
}
