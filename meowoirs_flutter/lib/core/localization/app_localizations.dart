import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// app name
  ///
  /// In en, this message translates to:
  /// **'Meowoirs'**
  String get appName;

  /// tagline
  ///
  /// In en, this message translates to:
  /// **'Every cat has a story.'**
  String get tagline;

  /// nav home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// nav cats
  ///
  /// In en, this message translates to:
  /// **'Cats'**
  String get navCats;

  /// nav memories
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get navMemories;

  /// nav profile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// nav my story
  ///
  /// In en, this message translates to:
  /// **'My Story'**
  String get navMyStory;

  /// fab add memory
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get fabAddMemory;

  /// home title
  ///
  /// In en, this message translates to:
  /// **'Meowoirs'**
  String get homeTitle;

  /// home empty title
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any memories yet...'**
  String get homeEmptyTitle;

  /// home empty desc
  ///
  /// In en, this message translates to:
  /// **'The little moments you share with your cats will eventually become your own story.'**
  String get homeEmptyDesc;

  /// home empty add memory
  ///
  /// In en, this message translates to:
  /// **'Add Your First Memory'**
  String get homeEmptyAddMemory;

  /// home empty add cat
  ///
  /// In en, this message translates to:
  /// **'Add Your First Cat'**
  String get homeEmptyAddCat;

  /// home cats section title
  ///
  /// In en, this message translates to:
  /// **'Your Cats'**
  String get homeCatsSectionTitle;

  /// No description provided for @homeCatsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cat story} other{{count} cat stories}}'**
  String homeCatsSectionSubtitle(int count);

  /// home recent memories title
  ///
  /// In en, this message translates to:
  /// **'Recent Memories'**
  String get homeRecentMemoriesTitle;

  /// home recent memories view all
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeRecentMemoriesViewAll;

  /// home cats no memories title
  ///
  /// In en, this message translates to:
  /// **'Your cats are here.'**
  String get homeCatsNoMemoriesTitle;

  /// home cats no memories desc
  ///
  /// In en, this message translates to:
  /// **'Keep the first memory you share with them.'**
  String get homeCatsNoMemoriesDesc;

  /// cats title
  ///
  /// In en, this message translates to:
  /// **'My Cats'**
  String get catsTitle;

  /// cats action new cat
  ///
  /// In en, this message translates to:
  /// **'New Cat'**
  String get catsActionNewCat;

  /// cats subtitle default
  ///
  /// In en, this message translates to:
  /// **'Little stories touching your life.'**
  String get catsSubtitleDefault;

  /// No description provided for @catsSubtitleWithSummary.
  ///
  /// In en, this message translates to:
  /// **'Touching your life: {summary}'**
  String catsSubtitleWithSummary(String summary);

  /// cats filter all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catsFilterAll;

  /// cats filter home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catsFilterHome;

  /// cats filter street
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get catsFilterStreet;

  /// cats empty title
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a cat yet.'**
  String get catsEmptyTitle;

  /// cats empty desc
  ///
  /// In en, this message translates to:
  /// **'Start your story by adding a cat from your life.'**
  String get catsEmptyDesc;

  /// cats empty add cat
  ///
  /// In en, this message translates to:
  /// **'Add Your First Cat'**
  String get catsEmptyAddCat;

  /// cats filter empty home
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a home cat yet.'**
  String get catsFilterEmptyHome;

  /// cats filter empty home cta
  ///
  /// In en, this message translates to:
  /// **'Add Home Cat'**
  String get catsFilterEmptyHomeCta;

  /// cats filter empty street
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a street cat yet.'**
  String get catsFilterEmptyStreet;

  /// cats filter empty street cta
  ///
  /// In en, this message translates to:
  /// **'Add Street Cat'**
  String get catsFilterEmptyStreetCta;

  /// cats filter empty all
  ///
  /// In en, this message translates to:
  /// **'No cats found.'**
  String get catsFilterEmptyAll;

  /// cats filter empty all cta
  ///
  /// In en, this message translates to:
  /// **'Add Cat'**
  String get catsFilterEmptyAllCta;

  /// cat type home
  ///
  /// In en, this message translates to:
  /// **'Home Cat'**
  String get catTypeHome;

  /// cat type street
  ///
  /// In en, this message translates to:
  /// **'Street Cat'**
  String get catTypeStreet;

  /// No description provided for @catCardMemoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 memory} other{{count} memories}}'**
  String catCardMemoryCount(int count);

  /// No description provided for @catSummaryHomeAndStreet.
  ///
  /// In en, this message translates to:
  /// **'{homeCount} home · {streetCount} street'**
  String catSummaryHomeAndStreet(int homeCount, int streetCount);

  /// No description provided for @catSummaryTotalOnly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cat} other{{count} cats}}'**
  String catSummaryTotalOnly(int count);

  /// No description provided for @catPhotoContentDescription.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String catPhotoContentDescription(String name);

  /// add cat title
  ///
  /// In en, this message translates to:
  /// **'Add Cat'**
  String get addCatTitle;

  /// add cat subtitle
  ///
  /// In en, this message translates to:
  /// **'Their story begins here.'**
  String get addCatSubtitle;

  /// edit cat title
  ///
  /// In en, this message translates to:
  /// **'Edit Cat'**
  String get editCatTitle;

  /// edit cat subtitle
  ///
  /// In en, this message translates to:
  /// **'Update their details.'**
  String get editCatSubtitle;

  /// cat name label
  ///
  /// In en, this message translates to:
  /// **'Cat Name'**
  String get catNameLabel;

  /// cat name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Minnoş'**
  String get catNameHint;

  /// cat name required
  ///
  /// In en, this message translates to:
  /// **'Please enter the cat\'s name.'**
  String get catNameRequired;

  /// cat note label
  ///
  /// In en, this message translates to:
  /// **'Personal Note'**
  String get catNoteLabel;

  /// cat note hint
  ///
  /// In en, this message translates to:
  /// **'A little about this cat...'**
  String get catNoteHint;

  /// cat photo label
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get catPhotoLabel;

  /// cat type label
  ///
  /// In en, this message translates to:
  /// **'Cat Type'**
  String get catTypeLabel;

  /// cat type home desc
  ///
  /// In en, this message translates to:
  /// **'Your companion at home'**
  String get catTypeHomeDesc;

  /// cat type street desc
  ///
  /// In en, this message translates to:
  /// **'Your friend from the street'**
  String get catTypeStreetDesc;

  /// add photo
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// change photo
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changePhoto;

  /// remove photo
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePhoto;

  /// add photo semantic
  ///
  /// In en, this message translates to:
  /// **'Add cat photo'**
  String get addPhotoSemantic;

  /// selected photo semantic
  ///
  /// In en, this message translates to:
  /// **'Selected cat photo'**
  String get selectedPhotoSemantic;

  /// change photo semantic
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhotoSemantic;

  /// remove photo semantic
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoSemantic;

  /// memories title
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memoriesTitle;

  /// memories subtitle
  ///
  /// In en, this message translates to:
  /// **'Archive of little moments in your life.'**
  String get memoriesSubtitle;

  /// memories filter all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get memoriesFilterAll;

  /// memories empty title
  ///
  /// In en, this message translates to:
  /// **'No memories yet.'**
  String get memoriesEmptyTitle;

  /// memories empty desc
  ///
  /// In en, this message translates to:
  /// **'Start capturing the little moments you share with your cats.'**
  String get memoriesEmptyDesc;

  /// memories global empty title
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any memories yet.'**
  String get memoriesGlobalEmptyTitle;

  /// memories global empty desc
  ///
  /// In en, this message translates to:
  /// **'Little moments spent with your cats will gather here.'**
  String get memoriesGlobalEmptyDesc;

  /// memories global empty cta
  ///
  /// In en, this message translates to:
  /// **'Add Your First Memory'**
  String get memoriesGlobalEmptyCta;

  /// No description provided for @memoriesFilterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No memories for {catName} yet.'**
  String memoriesFilterEmptyTitle(String catName);

  /// memories filter empty desc
  ///
  /// In en, this message translates to:
  /// **'Save a little memory spent with them.'**
  String get memoriesFilterEmptyDesc;

  /// memories filter empty cta
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get memoriesFilterEmptyCta;

  /// memories error title
  ///
  /// In en, this message translates to:
  /// **'Could not load memories'**
  String get memoriesErrorTitle;

  /// memories error desc
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading memories. Please try again.'**
  String get memoriesErrorDesc;

  /// memories error retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get memoriesErrorRetry;

  /// No description provided for @memoriesCardSemantic.
  ///
  /// In en, this message translates to:
  /// **'Open memory saved with {catName}'**
  String memoriesCardSemantic(String catName);

  /// add memory title
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get addMemoryTitle;

  /// add memory subtitle
  ///
  /// In en, this message translates to:
  /// **'Keep a little memory from today.'**
  String get addMemorySubtitle;

  /// edit memory title
  ///
  /// In en, this message translates to:
  /// **'Edit Memory'**
  String get editMemoryTitle;

  /// edit memory subtitle
  ///
  /// In en, this message translates to:
  /// **'Update this memory.'**
  String get editMemorySubtitle;

  /// memory note label
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get memoryNoteLabel;

  /// memory note hint
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get memoryNoteHint;

  /// memory note hint long
  ///
  /// In en, this message translates to:
  /// **'What happened today? e.g. Fell asleep by the window again today...'**
  String get memoryNoteHintLong;

  /// memory who with
  ///
  /// In en, this message translates to:
  /// **'With who?'**
  String get memoryWhoWith;

  /// memory photo section title
  ///
  /// In en, this message translates to:
  /// **'A photo that reminds you of this memory'**
  String get memoryPhotoSectionTitle;

  /// memory what happened
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get memoryWhatHappened;

  /// memory cat mood section
  ///
  /// In en, this message translates to:
  /// **'Their mood'**
  String get memoryCatMoodSection;

  /// memory user mood section
  ///
  /// In en, this message translates to:
  /// **'How you felt?'**
  String get memoryUserMoodSection;

  /// memory when section
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get memoryWhenSection;

  /// memory saved
  ///
  /// In en, this message translates to:
  /// **'Saved ✓'**
  String get memorySaved;

  /// memory select cat
  ///
  /// In en, this message translates to:
  /// **'Select Cat'**
  String get memorySelectCat;

  /// memory cat required
  ///
  /// In en, this message translates to:
  /// **'Please select a cat for this memory.'**
  String get memoryCatRequired;

  /// memory photo label
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get memoryPhotoLabel;

  /// memory cat mood label
  ///
  /// In en, this message translates to:
  /// **'Cat\'s Mood'**
  String get memoryCatMoodLabel;

  /// memory user mood label
  ///
  /// In en, this message translates to:
  /// **'Your Mood'**
  String get memoryUserMoodLabel;

  /// memory date label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get memoryDateLabel;

  /// memory time label
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get memoryTimeLabel;

  /// memory detail title
  ///
  /// In en, this message translates to:
  /// **'Memory Detail'**
  String get memoryDetailTitle;

  /// memory not found title
  ///
  /// In en, this message translates to:
  /// **'Memory not found'**
  String get memoryNotFoundTitle;

  /// memory not found desc
  ///
  /// In en, this message translates to:
  /// **'This memory is no longer available or may have been deleted.'**
  String get memoryNotFoundDesc;

  /// memory mood section title
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get memoryMoodSectionTitle;

  /// No description provided for @memoryCatMoodFormat.
  ///
  /// In en, this message translates to:
  /// **'Their mood: {mood}'**
  String memoryCatMoodFormat(String mood);

  /// No description provided for @memoryUserMoodFormat.
  ///
  /// In en, this message translates to:
  /// **'Your mood: {mood}'**
  String memoryUserMoodFormat(String mood);

  /// cat detail title
  ///
  /// In en, this message translates to:
  /// **'Cat Story'**
  String get catDetailTitle;

  /// cat not found title
  ///
  /// In en, this message translates to:
  /// **'Cat not found'**
  String get catNotFoundTitle;

  /// cat not found desc
  ///
  /// In en, this message translates to:
  /// **'This story is no longer available or may have been deleted.'**
  String get catNotFoundDesc;

  /// No description provided for @catDetailStorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Little moments you shared together. {memoryText}'**
  String catDetailStorySubtitle(String memoryText);

  /// cat detail memory count zero
  ///
  /// In en, this message translates to:
  /// **'This story will begin with its first memory.'**
  String get catDetailMemoryCountZero;

  /// cat detail memory count single
  ///
  /// In en, this message translates to:
  /// **'1 little moment here.'**
  String get catDetailMemoryCountSingle;

  /// No description provided for @catDetailMemoryCountMultiple.
  ///
  /// In en, this message translates to:
  /// **'{count} little moments here.'**
  String catDetailMemoryCountMultiple(int count);

  /// cat detail memories section title
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get catDetailMemoriesSectionTitle;

  /// No description provided for @catDetailMemoriesSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 memory recorded} other{{count} memories recorded}}'**
  String catDetailMemoriesSectionSubtitle(int count);

  /// cat detail empty memories title
  ///
  /// In en, this message translates to:
  /// **'The story is just beginning.'**
  String get catDetailEmptyMemoriesTitle;

  /// cat detail empty memories desc
  ///
  /// In en, this message translates to:
  /// **'You can save the first little moment you shared with this cat here.'**
  String get catDetailEmptyMemoriesDesc;

  /// cat detail empty memories cta
  ///
  /// In en, this message translates to:
  /// **'Add First Memory'**
  String get catDetailEmptyMemoriesCta;

  /// cat detail action add memory
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get catDetailActionAddMemory;

  /// cat detail note title
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get catDetailNoteTitle;

  /// No description provided for @catDetailPhotoSemantic.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String catDetailPhotoSemantic(String name);

  /// cat detail back semantic
  ///
  /// In en, this message translates to:
  /// **'Go back from cat details'**
  String get catDetailBackSemantic;

  /// cat detail delete semantic
  ///
  /// In en, this message translates to:
  /// **'Delete cat'**
  String get catDetailDeleteSemantic;

  /// cat detail edit semantic
  ///
  /// In en, this message translates to:
  /// **'Edit cat'**
  String get catDetailEditSemantic;

  /// profile title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// profile greeting prefix
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get profileGreetingPrefix;

  /// profile default title
  ///
  /// In en, this message translates to:
  /// **'Your Story'**
  String get profileDefaultTitle;

  /// profile subtitle
  ///
  /// In en, this message translates to:
  /// **'This is your personal space in Meowoirs.'**
  String get profileSubtitle;

  /// profile edit button
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditButton;

  /// profile edit dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditDialogTitle;

  /// profile nickname label
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get profileNicknameLabel;

  /// profile nickname hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Luna'**
  String get profileNicknameHint;

  /// profile select avatar
  ///
  /// In en, this message translates to:
  /// **'Choose Avatar'**
  String get profileSelectAvatar;

  /// profile save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// profile cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// favorite cat title
  ///
  /// In en, this message translates to:
  /// **'Favorite Cat'**
  String get favoriteCatTitle;

  /// favorite cat change
  ///
  /// In en, this message translates to:
  /// **'Change Favorite Cat'**
  String get favoriteCatChange;

  /// favorite cat select
  ///
  /// In en, this message translates to:
  /// **'Select Favorite Cat'**
  String get favoriteCatSelect;

  /// favorite cat empty title
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a favorite cat yet.'**
  String get favoriteCatEmptyTitle;

  /// favorite cat empty cta
  ///
  /// In en, this message translates to:
  /// **'Add Your First Cat'**
  String get favoriteCatEmptyCta;

  /// favorite cat none selected
  ///
  /// In en, this message translates to:
  /// **'No favorite cat selected yet.'**
  String get favoriteCatNoneSelected;

  /// favorite cat dialog title
  ///
  /// In en, this message translates to:
  /// **'Select Favorite Cat'**
  String get favoriteCatDialogTitle;

  /// my story title
  ///
  /// In en, this message translates to:
  /// **'My Story'**
  String get myStoryTitle;

  /// my story subtitle
  ///
  /// In en, this message translates to:
  /// **'Little moments gathered between you and your cats.'**
  String get myStorySubtitle;

  /// my story view all
  ///
  /// In en, this message translates to:
  /// **'View Full Story'**
  String get myStoryViewAll;

  /// my story your story
  ///
  /// In en, this message translates to:
  /// **'Your Meowoirs'**
  String get myStoryYourStory;

  /// my story cats section
  ///
  /// In en, this message translates to:
  /// **'Your Cats'**
  String get myStoryCatsSection;

  /// my story see all
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get myStorySeeAll;

  /// my story most remembered title
  ///
  /// In en, this message translates to:
  /// **'Most remembered'**
  String get myStoryMostRememberedTitle;

  /// No description provided for @myStoryMostRememberedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 memory recorded} other{{count} memories recorded}}'**
  String myStoryMostRememberedSubtitle(int count);

  /// my story recent moment
  ///
  /// In en, this message translates to:
  /// **'Recent Moment'**
  String get myStoryRecentMoment;

  /// my story beginning title
  ///
  /// In en, this message translates to:
  /// **'Your first moment in Meowoirs'**
  String get myStoryBeginningTitle;

  /// my story completely empty title
  ///
  /// In en, this message translates to:
  /// **'Your story will begin here.'**
  String get myStoryCompletelyEmptyTitle;

  /// my story completely empty subtitle
  ///
  /// In en, this message translates to:
  /// **'The little moments shared with your cats will turn into your own story over time.'**
  String get myStoryCompletelyEmptySubtitle;

  /// my story completely empty add memory
  ///
  /// In en, this message translates to:
  /// **'Add First Memory'**
  String get myStoryCompletelyEmptyAddMemory;

  /// my story completely empty add cat
  ///
  /// In en, this message translates to:
  /// **'Add First Cat'**
  String get myStoryCompletelyEmptyAddCat;

  /// my story partial empty title
  ///
  /// In en, this message translates to:
  /// **'No memories to tell yet.'**
  String get myStoryPartialEmptyTitle;

  /// my story partial empty subtitle
  ///
  /// In en, this message translates to:
  /// **'Your cats are here. Save the first little moment you shared with them.'**
  String get myStoryPartialEmptySubtitle;

  /// my story partial empty add memory
  ///
  /// In en, this message translates to:
  /// **'Add First Memory'**
  String get myStoryPartialEmptyAddMemory;

  /// my story error title
  ///
  /// In en, this message translates to:
  /// **'Could not load story'**
  String get myStoryErrorTitle;

  /// my story error desc
  ///
  /// In en, this message translates to:
  /// **'A problem occurred while loading your story.'**
  String get myStoryErrorDesc;

  /// my story error retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get myStoryErrorRetry;

  /// No description provided for @myStoryMostRememberedSemantic.
  ///
  /// In en, this message translates to:
  /// **'{catName}, most remembered cat. {count} memories.'**
  String myStoryMostRememberedSemantic(String catName, int count);

  /// No description provided for @myStoryBeginningSemantic.
  ///
  /// In en, this message translates to:
  /// **'Your first moment in Meowoirs: {date}'**
  String myStoryBeginningSemantic(String date);

  /// stat cats
  ///
  /// In en, this message translates to:
  /// **'Cats'**
  String get statCats;

  /// stat memories
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get statMemories;

  /// stat home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get statHome;

  /// stat street
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get statStreet;

  /// settings title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// settings appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// settings theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// theme system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// theme light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// theme dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// settings privacy legal
  ///
  /// In en, this message translates to:
  /// **'Privacy & Legal'**
  String get settingsPrivacyLegal;

  /// settings privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// settings terms of service
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsOfService;

  /// settings ad privacy
  ///
  /// In en, this message translates to:
  /// **'Ad Privacy Options'**
  String get settingsAdPrivacy;

  /// privacy pending title
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get privacyPendingTitle;

  /// privacy pending desc
  ///
  /// In en, this message translates to:
  /// **'Our Privacy Policy and Terms of Service will soon be available online.'**
  String get privacyPendingDesc;

  /// ump not required
  ///
  /// In en, this message translates to:
  /// **'Ad privacy options are not required for your region or current session.'**
  String get umpNotRequired;

  /// subtitle for UMP privacy options card
  ///
  /// In en, this message translates to:
  /// **'Manage ad preferences and permissions'**
  String get umpPrivacySubtitle;

  /// settings language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// settings app language
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguage;

  /// settings reach us
  ///
  /// In en, this message translates to:
  /// **'Reach Us'**
  String get settingsReachUs;

  /// reach us thank you title
  ///
  /// In en, this message translates to:
  /// **'Thank you for using Meowoirs.'**
  String get reachUsThankYouTitle;

  /// reach us thank you desc
  ///
  /// In en, this message translates to:
  /// **'We are happy that every little memory turns into a personal story with you.'**
  String get reachUsThankYouDesc;

  /// reach us action suggestion
  ///
  /// In en, this message translates to:
  /// **'Send Suggestion'**
  String get reachUsActionSuggestion;

  /// reach us action bug
  ///
  /// In en, this message translates to:
  /// **'Report Bug'**
  String get reachUsActionBug;

  /// reach us action contact
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get reachUsActionContact;

  /// reach us no email app
  ///
  /// In en, this message translates to:
  /// **'No email application found on this device.'**
  String get reachUsNoEmailApp;

  /// settings app
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get settingsApp;

  /// No description provided for @versionFormat.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionFormat(String version);

  /// No description provided for @versionBuildFormat.
  ///
  /// In en, this message translates to:
  /// **'Version {version} (Build {build})'**
  String versionBuildFormat(String version, int build);

  /// action edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// action delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// action cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// action save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// action save changes
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get actionSaveChanges;

  /// action back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// action retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// loading
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// delete cat title
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this cat?'**
  String get deleteCatTitle;

  /// delete cat message
  ///
  /// In en, this message translates to:
  /// **'The cat profile will be deleted. Saved memories will be preserved.'**
  String get deleteCatMessage;

  /// delete memory title
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this memory?'**
  String get deleteMemoryTitle;

  /// delete memory message
  ///
  /// In en, this message translates to:
  /// **'This memory will be permanently deleted.'**
  String get deleteMemoryMessage;

  /// error generic operation
  ///
  /// In en, this message translates to:
  /// **'An error occurred during the operation. Please try again.'**
  String get errorGenericOperation;

  /// cat save error
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving the cat. Please try again.'**
  String get catSaveError;

  /// memory save error
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving the memory. Please try again.'**
  String get memorySaveError;

  /// cat delete error
  ///
  /// In en, this message translates to:
  /// **'An error occurred while deleting the cat. Please try again.'**
  String get catDeleteError;

  /// memory delete error
  ///
  /// In en, this message translates to:
  /// **'An error occurred while deleting the memory. Please try again.'**
  String get memoryDeleteError;

  /// photo load failed
  ///
  /// In en, this message translates to:
  /// **'Photo could not be loaded'**
  String get photoLoadFailed;

  /// legal view online
  ///
  /// In en, this message translates to:
  /// **'View Online'**
  String get legalViewOnline;

  /// legal document close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get legalDocumentClose;

  /// legal data deletion
  ///
  /// In en, this message translates to:
  /// **'Data & Deletion'**
  String get legalDataDeletion;

  /// legal third party
  ///
  /// In en, this message translates to:
  /// **'Third-Party Services'**
  String get legalThirdParty;

  /// legal advertising consent
  ///
  /// In en, this message translates to:
  /// **'Advertising & Consent'**
  String get legalAdvertisingConsent;

  /// legal disclaimer
  ///
  /// In en, this message translates to:
  /// **'Legal Disclaimer'**
  String get legalDisclaimer;

  /// legal document load error
  ///
  /// In en, this message translates to:
  /// **'Could not load document.'**
  String get legalDocumentLoadError;

  /// legal document retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get legalDocumentRetry;

  /// onboarding skip
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get onboardingSkip;

  /// onboarding continue
  ///
  /// In en, this message translates to:
  /// **'Continue →'**
  String get onboardingContinue;

  /// onboarding step1 chap
  ///
  /// In en, this message translates to:
  /// **'VOLUME I — CHAPTER 01'**
  String get onboardingStep1Chap;

  /// onboarding step1 badge
  ///
  /// In en, this message translates to:
  /// **'MORNING LIGHT'**
  String get onboardingStep1Badge;

  /// onboarding step1 quote
  ///
  /// In en, this message translates to:
  /// **'«Like a quiet whisper...»'**
  String get onboardingStep1Quote;

  /// onboarding step1 intro
  ///
  /// In en, this message translates to:
  /// **'INTRODUCTORY NOTE'**
  String get onboardingStep1Intro;

  /// onboarding step1 intro sub
  ///
  /// In en, this message translates to:
  /// **'OPENING'**
  String get onboardingStep1IntroSub;

  /// onboarding step1 title
  ///
  /// In en, this message translates to:
  /// **'Every cat has a story.'**
  String get onboardingStep1Title;

  /// onboarding step1 desc
  ///
  /// In en, this message translates to:
  /// **'Meowoirs is your personal space to keep the little moments, photos, and stories you share with your cats.'**
  String get onboardingStep1Desc;

  /// onboarding step1 feature title
  ///
  /// In en, this message translates to:
  /// **'Create Your Personal Archive'**
  String get onboardingStep1FeatureTitle;

  /// onboarding step1 feature desc
  ///
  /// In en, this message translates to:
  /// **'Build your own memory archive with photos, notes, and little moments.'**
  String get onboardingStep1FeatureDesc;

  /// onboarding step1 footer1
  ///
  /// In en, this message translates to:
  /// **'MEOWOIRS ARCHIVE'**
  String get onboardingStep1Footer1;

  /// onboarding step1 footer2
  ///
  /// In en, this message translates to:
  /// **'FIRST PAGE'**
  String get onboardingStep1Footer2;

  /// onboarding step2 chap
  ///
  /// In en, this message translates to:
  /// **'CHAPTER II — DIARY FRAGMENTS'**
  String get onboardingStep2Chap;

  /// onboarding step2 title
  ///
  /// In en, this message translates to:
  /// **'Keep the little moments.'**
  String get onboardingStep2Title;

  /// onboarding step2 subtitle
  ///
  /// In en, this message translates to:
  /// **'A photo, a few words, and the feeling of that moment.'**
  String get onboardingStep2Subtitle;

  /// onboarding step2 badge1
  ///
  /// In en, this message translates to:
  /// **'ANNO. 128'**
  String get onboardingStep2Badge1;

  /// onboarding step2 badge2
  ///
  /// In en, this message translates to:
  /// **'08:45 Morning Sleep'**
  String get onboardingStep2Badge2;

  /// onboarding step2 date
  ///
  /// In en, this message translates to:
  /// **'October 14'**
  String get onboardingStep2Date;

  /// onboarding step2 mood
  ///
  /// In en, this message translates to:
  /// **'Peaceful'**
  String get onboardingStep2Mood;

  /// onboarding step2 editorial text
  ///
  /// In en, this message translates to:
  /// **'Meowoirs turns ordinary moments into little stories you won\'t want to forget.'**
  String get onboardingStep2EditorialText;

  /// onboarding step2 footer1
  ///
  /// In en, this message translates to:
  /// **'PERSONAL ARCHIVE'**
  String get onboardingStep2Footer1;

  /// onboarding step2 footer2
  ///
  /// In en, this message translates to:
  /// **'LITTLE MOMENTS'**
  String get onboardingStep2Footer2;

  /// onboarding step3 chap
  ///
  /// In en, this message translates to:
  /// **'CHAPTER III — IN YOUR STORY'**
  String get onboardingStep3Chap;

  /// onboarding step3 title
  ///
  /// In en, this message translates to:
  /// **'Every cat can be in your story.'**
  String get onboardingStep3Title;

  /// onboarding step3 desc
  ///
  /// In en, this message translates to:
  /// **'From the cat in your home to a friend you met on the street, keep the little moments that touch your life.'**
  String get onboardingStep3Desc;

  /// onboarding step3 home badge
  ///
  /// In en, this message translates to:
  /// **'AT HOME'**
  String get onboardingStep3HomeBadge;

  /// onboarding step3 home title
  ///
  /// In en, this message translates to:
  /// **'Our Home\'s Story'**
  String get onboardingStep3HomeTitle;

  /// onboarding step3 street badge
  ///
  /// In en, this message translates to:
  /// **'STREET STORY'**
  String get onboardingStep3StreetBadge;

  /// onboarding step3 street title
  ///
  /// In en, this message translates to:
  /// **'Spirit of the Street'**
  String get onboardingStep3StreetTitle;

  /// onboarding step3 street subtitle
  ///
  /// In en, this message translates to:
  /// **'Olive — Old friend from the neighborhood'**
  String get onboardingStep3StreetSubtitle;

  /// onboarding step3 feature title
  ///
  /// In en, this message translates to:
  /// **'At Home or On the Street'**
  String get onboardingStep3FeatureTitle;

  /// onboarding step3 feature desc
  ///
  /// In en, this message translates to:
  /// **'Include the cats in your home or those you meet on the street in your own story.'**
  String get onboardingStep3FeatureDesc;

  /// onboarding step3 footer1
  ///
  /// In en, this message translates to:
  /// **'MEOWOIRS ARCHIVE'**
  String get onboardingStep3Footer1;

  /// onboarding step3 footer2
  ///
  /// In en, this message translates to:
  /// **'EVERY CAT'**
  String get onboardingStep3Footer2;

  /// onboarding step4 chap
  ///
  /// In en, this message translates to:
  /// **'CHAPTER IV • PRIVACY & TRUST'**
  String get onboardingStep4Chap;

  /// onboarding step4 title
  ///
  /// In en, this message translates to:
  /// **'Your story is yours.'**
  String get onboardingStep4Title;

  /// onboarding step4 desc
  ///
  /// In en, this message translates to:
  /// **'Your memories and photos stay on your device. Meowoirs does not store them on its servers and does not require an account or cloud sync.'**
  String get onboardingStep4Desc;

  /// onboarding step4 feature title
  ///
  /// In en, this message translates to:
  /// **'Stays on Your Device'**
  String get onboardingStep4FeatureTitle;

  /// onboarding step4 feature desc
  ///
  /// In en, this message translates to:
  /// **'Your cat profiles, photos, notes, and memories are stored locally on your device.'**
  String get onboardingStep4FeatureDesc;

  /// onboarding step4 privacy checkbox
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Privacy Policy.'**
  String get onboardingStep4PrivacyCheckbox;

  /// onboarding step4 privacy link
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get onboardingStep4PrivacyLink;

  /// onboarding step4 terms checkbox
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Terms of Service.'**
  String get onboardingStep4TermsCheckbox;

  /// onboarding step4 terms link
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get onboardingStep4TermsLink;

  /// onboarding step4 combined legal acceptance checkbox
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Privacy Policy and Terms of Service.'**
  String get onboardingStep4CombinedCheckbox;

  /// onboarding step4 start
  ///
  /// In en, this message translates to:
  /// **'Start Meowoirs →'**
  String get onboardingStep4Start;

  /// onboarding step4 footer
  ///
  /// In en, this message translates to:
  /// **'MEOWOIRS • PERSONAL ARCHIVE'**
  String get onboardingStep4Footer;

  /// onboarding legal ok
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get onboardingLegalOk;

  /// avatar desc warm cat
  ///
  /// In en, this message translates to:
  /// **'Warm ginger cat'**
  String get avatarDescWarmCat;

  /// avatar desc sage cat
  ///
  /// In en, this message translates to:
  /// **'Calm sage cat'**
  String get avatarDescSageCat;

  /// avatar desc lavender cat
  ///
  /// In en, this message translates to:
  /// **'Dreamy lavender cat'**
  String get avatarDescLavenderCat;

  /// avatar desc curious cat
  ///
  /// In en, this message translates to:
  /// **'Curious cat'**
  String get avatarDescCuriousCat;

  /// avatar desc cozy cat
  ///
  /// In en, this message translates to:
  /// **'Cozy sleeping cat'**
  String get avatarDescCozyCat;

  /// avatar desc gentle paw
  ///
  /// In en, this message translates to:
  /// **'Gentle paw print'**
  String get avatarDescGentlePaw;

  /// avatar desc star gazer
  ///
  /// In en, this message translates to:
  /// **'Star gazing cat'**
  String get avatarDescStarGazer;

  /// avatar desc book cat
  ///
  /// In en, this message translates to:
  /// **'Book lover cat'**
  String get avatarDescBookCat;

  /// avatar desc sunlit cat
  ///
  /// In en, this message translates to:
  /// **'Sunlit resting cat'**
  String get avatarDescSunlitCat;

  /// avatar desc whisker heart
  ///
  /// In en, this message translates to:
  /// **'Whisker heart'**
  String get avatarDescWhiskerHeart;

  /// debug panel unlocked
  ///
  /// In en, this message translates to:
  /// **'Developer panel unlocked'**
  String get debugPanelUnlocked;

  /// debug onboarding completed
  ///
  /// In en, this message translates to:
  /// **'Onboarding Completed'**
  String get debugOnboardingCompleted;

  /// debug accepted legal version
  ///
  /// In en, this message translates to:
  /// **'Accepted Legal Version'**
  String get debugAcceptedLegalVersion;

  /// debug reset onboarding
  ///
  /// In en, this message translates to:
  /// **'DEVELOPER: RESET ONBOARDING'**
  String get debugResetOnboarding;

  /// debug onboarding reset toast
  ///
  /// In en, this message translates to:
  /// **'Onboarding status reset'**
  String get debugOnboardingResetToast;

  /// profile nickname placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. Luna'**
  String get profileNicknamePlaceholder;

  /// favorite cat section title
  ///
  /// In en, this message translates to:
  /// **'Favorite Cat'**
  String get favoriteCatSectionTitle;

  /// favorite cat change button
  ///
  /// In en, this message translates to:
  /// **'Change Favorite Cat'**
  String get favoriteCatChangeButton;

  /// favorite cat select button
  ///
  /// In en, this message translates to:
  /// **'Select Favorite Cat'**
  String get favoriteCatSelectButton;

  /// my story section title
  ///
  /// In en, this message translates to:
  /// **'My Story'**
  String get myStorySectionTitle;

  /// profile settings button
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsButton;

  /// tooltip back
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get tooltipBack;

  /// semantics selected
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get semanticsSelected;

  /// semantics not selected
  ///
  /// In en, this message translates to:
  /// **'not selected'**
  String get semanticsNotSelected;

  /// mood happy
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get moodHappy;

  /// mood curious
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get moodCurious;

  /// mood sleepy
  ///
  /// In en, this message translates to:
  /// **'Sleepy'**
  String get moodSleepy;

  /// mood playful
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get moodPlayful;

  /// mood calm
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// mood affectionate
  ///
  /// In en, this message translates to:
  /// **'Affectionate'**
  String get moodAffectionate;

  /// mood peaceful
  ///
  /// In en, this message translates to:
  /// **'Peaceful'**
  String get moodPeaceful;

  /// mood nostalgic
  ///
  /// In en, this message translates to:
  /// **'Nostalgic'**
  String get moodNostalgic;

  /// mood joyful
  ///
  /// In en, this message translates to:
  /// **'Joyful'**
  String get moodJoyful;

  /// mood emotional
  ///
  /// In en, this message translates to:
  /// **'Emotional'**
  String get moodEmotional;

  /// No description provided for @addMemorySelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date: {date}'**
  String addMemorySelectDate(String date);

  /// add memory cat empty action
  ///
  /// In en, this message translates to:
  /// **'Add Cat'**
  String get addMemoryCatEmptyAction;

  /// No description provided for @memoryCatNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'{catName}\'s memory: {note}'**
  String memoryCatNoteLabel(String catName, String note);

  /// story narrative empty
  ///
  /// In en, this message translates to:
  /// **'The little moments you share with your cats will eventually become your own story.'**
  String get storyNarrativeEmpty;

  /// story narrative cats no memories
  ///
  /// In en, this message translates to:
  /// **'Your cats are here. Keep the first little moment you share with them.'**
  String get storyNarrativeCatsNoMemories;

  /// No description provided for @storyNarrativeSingleCat.
  ///
  /// In en, this message translates to:
  /// **'{catName} has {count, plural, =1{1 little moment} other{{count} little moments}} kept here.'**
  String storyNarrativeSingleCat(String catName, int count);

  /// No description provided for @storyNarrativeHomeAndStreet.
  ///
  /// In en, this message translates to:
  /// **'You\'ve gathered {memoriesCount} little moments with {catsCount} friends. Warm moments at home and little street stories together.'**
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount);

  /// No description provided for @storyNarrativeGeneral.
  ///
  /// In en, this message translates to:
  /// **'You\'ve gathered {memoriesCount} little moments with {catsCount} cats. Over time, these moments form your Meowoirs story.'**
  String storyNarrativeGeneral(int memoriesCount, int catsCount);

  /// legal title privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalTitlePrivacyPolicy;

  /// legal title terms of service
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTitleTermsOfService;

  /// legal title data deletion
  ///
  /// In en, this message translates to:
  /// **'Data Deletion Policy'**
  String get legalTitleDataDeletion;

  /// legal title third party services
  ///
  /// In en, this message translates to:
  /// **'Third-Party Services'**
  String get legalTitleThirdPartyServices;

  /// legal title advertising and consent
  ///
  /// In en, this message translates to:
  /// **'Advertising & Consent Policy'**
  String get legalTitleAdvertisingAndConsent;

  /// legal title legal disclaimer
  ///
  /// In en, this message translates to:
  /// **'Legal Disclaimer'**
  String get legalTitleLegalDisclaimer;

  /// Label for the memories view menu
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get memoriesViewMenuLabel;

  /// Accessibility semantic for the memories view menu
  ///
  /// In en, this message translates to:
  /// **'View options'**
  String get memoriesViewMenuSemantic;

  /// Tiles view mode
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get memoriesViewModeTiles;

  /// Large Icons view mode
  ///
  /// In en, this message translates to:
  /// **'Large Icons'**
  String get memoriesViewModeLargeIcons;

  /// Small Icons view mode
  ///
  /// In en, this message translates to:
  /// **'Small Icons'**
  String get memoriesViewModeSmallIcons;

  /// List view mode
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get memoriesViewModeList;

  /// Content view mode
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get memoriesViewModeContent;

  /// No description provided for @profileTryOtherAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Try Our Other Apps'**
  String get profileTryOtherAppsTitle;

  /// No description provided for @profileTryOtherAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover more apps from LIMANEX'**
  String get profileTryOtherAppsSubtitle;

  /// No description provided for @profileComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get profileComingSoonTitle;

  /// No description provided for @profileComingSoonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See upcoming features'**
  String get profileComingSoonSubtitle;

  /// No description provided for @limanexAppsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Try Our Other Apps'**
  String get limanexAppsPageTitle;

  /// No description provided for @limanexStudioBadge.
  ///
  /// In en, this message translates to:
  /// **'LIMANEX STUDIO'**
  String get limanexStudioBadge;

  /// No description provided for @limanexStudioWelcome.
  ///
  /// In en, this message translates to:
  /// **'Crafted with care by LIMANEX. Discover other thoughtful applications from our studio.'**
  String get limanexStudioWelcome;

  /// No description provided for @vitaCaseAppName.
  ///
  /// In en, this message translates to:
  /// **'VitaCase'**
  String get vitaCaseAppName;

  /// No description provided for @vitaCaseTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Health & Wellness Companion'**
  String get vitaCaseTagline;

  /// No description provided for @vitaCaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Organize your medical documents, track appointments, and manage daily medication reminders privately on your device.'**
  String get vitaCaseDescription;

  /// No description provided for @vitaCaseCtaExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore VitaCase'**
  String get vitaCaseCtaExplore;

  /// No description provided for @vitaCaseLaunchFallbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not open the store link on this device.'**
  String get vitaCaseLaunchFallbackMessage;

  /// No description provided for @vitaCasePromoPlaceholderLabel.
  ///
  /// In en, this message translates to:
  /// **'VitaCase Preview'**
  String get vitaCasePromoPlaceholderLabel;

  /// No description provided for @comingSoonPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoonPageTitle;

  /// No description provided for @comingSoonHeaderIntro.
  ///
  /// In en, this message translates to:
  /// **'Exciting new features are on the way to make Meowoirs even more special!'**
  String get comingSoonHeaderIntro;

  /// No description provided for @comingSoonFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Memory Collage'**
  String get comingSoonFeature1Title;

  /// No description provided for @comingSoonFeature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Create, edit, save, reopen, delete, and export beautiful memory collages using 2–6 photos and three templates, with optional title, date, and cat association.'**
  String get comingSoonFeature1Desc;

  /// No description provided for @comingSoonFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Cat Timeline'**
  String get comingSoonFeature2Title;

  /// No description provided for @comingSoonFeature2Desc.
  ///
  /// In en, this message translates to:
  /// **'Bring a cat\'s memories together in chronological order, with date-based navigation, first encounters, and important moments.'**
  String get comingSoonFeature2Desc;

  /// No description provided for @comingSoonFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'On This Day'**
  String get comingSoonFeature3Title;

  /// No description provided for @comingSoonFeature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Rediscover memories saved on the same date in previous years, bringing old photos and meaningful moments back to the surface.'**
  String get comingSoonFeature3Desc;

  /// No description provided for @comingSoonFeature4Title.
  ///
  /// In en, this message translates to:
  /// **'Our Story'**
  String get comingSoonFeature4Title;

  /// No description provided for @comingSoonFeature4Desc.
  ///
  /// In en, this message translates to:
  /// **'A personal story page featuring the date a user met their cat, meaningful milestones, selected photos, and special memories.'**
  String get comingSoonFeature4Desc;

  /// No description provided for @comingSoonFeature5Title.
  ///
  /// In en, this message translates to:
  /// **'Memory Reminders'**
  String get comingSoonFeature5Title;

  /// No description provided for @comingSoonFeature5Desc.
  ///
  /// In en, this message translates to:
  /// **'Optional local reminders, reminder preferences, and controlled notifications to revisit meaningful memories.'**
  String get comingSoonFeature5Desc;

  /// No description provided for @comingSoonFeature6Title.
  ///
  /// In en, this message translates to:
  /// **'Archive Improvements'**
  String get comingSoonFeature6Title;

  /// No description provided for @comingSoonFeature6Desc.
  ///
  /// In en, this message translates to:
  /// **'Improved memory search, date and cat filters, favorites, and faster archive navigation.'**
  String get comingSoonFeature6Desc;

  /// No description provided for @comingSoonFeature7Title.
  ///
  /// In en, this message translates to:
  /// **'Shareable Memory Designs'**
  String get comingSoonFeature7Title;

  /// No description provided for @comingSoonFeature7Desc.
  ///
  /// In en, this message translates to:
  /// **'More collage layouts, additional visual themes, and story-style export formats for sharing selected memories.'**
  String get comingSoonFeature7Desc;

  /// No description provided for @comingSoonFeature8Title.
  ///
  /// In en, this message translates to:
  /// **'Personal Archive Tools'**
  String get comingSoonFeature8Title;

  /// No description provided for @comingSoonFeature8Desc.
  ///
  /// In en, this message translates to:
  /// **'Explore local archive export and restore options, improve file integrity, storage management, and protection against data loss.'**
  String get comingSoonFeature8Desc;

  /// No description provided for @legalConsentPrivacyCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Privacy Policy.'**
  String get legalConsentPrivacyCheckbox;

  /// No description provided for @legalConsentExitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get legalConsentExitApp;

  /// Legal version and effective date badge
  ///
  /// In en, this message translates to:
  /// **'Legal Version {version} · Effective {date}'**
  String legalConsentVersionBadge(String version, String date);

  /// No description provided for @legalConsentGateDescription.
  ///
  /// In en, this message translates to:
  /// **'We\'ve updated our Privacy Policy and Terms of Service. Please review and accept the updated documents to continue using Meowoirs.'**
  String get legalConsentGateDescription;

  /// No description provided for @legalConsentGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Updated Privacy Policy & Terms'**
  String get legalConsentGateTitle;

  /// No description provided for @legalConsentReadDocumentHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to read'**
  String get legalConsentReadDocumentHint;

  /// No description provided for @legalConsentDeclinedNotice.
  ///
  /// In en, this message translates to:
  /// **'Acceptance of both documents is required to use Meowoirs. You may close the app at any time.'**
  String get legalConsentDeclinedNotice;

  /// No description provided for @legalConsentReviewSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Updated Documents'**
  String get legalConsentReviewSectionTitle;

  /// No description provided for @legalConsentAcceptContinue.
  ///
  /// In en, this message translates to:
  /// **'Accept & Continue'**
  String get legalConsentAcceptContinue;

  /// No description provided for @legalConsentTermsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Terms of Service.'**
  String get legalConsentTermsCheckbox;

  /// No description provided for @legalTitleKvkkNotice.
  ///
  /// In en, this message translates to:
  /// **'KVKK Privacy Notice (Turkish)'**
  String get legalTitleKvkkNotice;

  /// Title for GDPR Privacy Notice applicable in EU, EEA, and UK
  ///
  /// In en, this message translates to:
  /// **'GDPR Privacy Notice (EU / EEA / UK)'**
  String get legalTitleGdprNotice;

  /// Legal version badge when effective date is pending publication
  ///
  /// In en, this message translates to:
  /// **'Legal Version {version} · Effective date: {status}'**
  String legalConsentVersionBadgePending(String version, String status);

  /// No description provided for @premiumActiveReturnCta.
  ///
  /// In en, this message translates to:
  /// **'Return to Meowoirs'**
  String get premiumActiveReturnCta;

  /// No description provided for @premiumActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting Meowoirs. Your Premium benefits are unlocked on this device.'**
  String get premiumActiveSubtitle;

  /// No description provided for @premiumActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Meowoirs Premium is Active!'**
  String get premiumActiveTitle;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'MEOWOIRS PREMIUM'**
  String get premiumBadge;

  /// No description provided for @premiumBenefitAdFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Enjoy Meowoirs without banner or interstitial ads while your Premium subscription is active.'**
  String get premiumBenefitAdFreeDesc;

  /// No description provided for @premiumBenefitAdFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad-Free Experience'**
  String get premiumBenefitAdFreeTitle;

  /// No description provided for @premiumBenefitCollageDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive immediate access when the upcoming Memory Collage feature launches in Meowoirs.'**
  String get premiumBenefitCollageDesc;

  /// No description provided for @premiumBenefitCollageTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Collage (Upcoming)'**
  String get premiumBenefitCollageTitle;

  /// No description provided for @premiumBenefitImmediateDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock current and upcoming Premium capabilities as soon as they become available.'**
  String get premiumBenefitImmediateDesc;

  /// No description provided for @premiumBenefitImmediateTitle.
  ///
  /// In en, this message translates to:
  /// **'Immediate Premium Access'**
  String get premiumBenefitImmediateTitle;

  /// No description provided for @premiumBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What Premium Unlocks'**
  String get premiumBenefitsTitle;

  /// No description provided for @premiumBillingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get premiumBillingMonthly;

  /// No description provided for @premiumBillingSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Billed every 6 months'**
  String get premiumBillingSixMonths;

  /// No description provided for @premiumBillingThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Billed every 3 months'**
  String get premiumBillingThreeMonths;

  /// No description provided for @premiumChoosePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get premiumChoosePlanTitle;

  /// Primary button label when selected plan offers an eligible free trial
  ///
  /// In en, this message translates to:
  /// **'Start {days}-Day Free Trial'**
  String premiumCtaStartTrial(int days);

  /// Primary button label showing dynamic localized price
  ///
  /// In en, this message translates to:
  /// **'Continue • {price}'**
  String premiumCtaSubscribe(String price);

  /// No description provided for @premiumCtaSubscribeFallback.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get premiumCtaSubscribeFallback;

  /// No description provided for @premiumEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ad-free experience & upcoming Premium features'**
  String get premiumEntrySubtitle;

  /// No description provided for @premiumHeroPill.
  ///
  /// In en, this message translates to:
  /// **'Every cat deserves a quiet sanctuary'**
  String get premiumHeroPill;

  /// No description provided for @premiumHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support Meowoirs with an ad-free journal experience and immediate access to Premium features.'**
  String get premiumHeroSubtitle;

  /// No description provided for @premiumHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep Your Stories Without Interruptions'**
  String get premiumHeroTitle;

  /// No description provided for @premiumManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get premiumManageSubscription;

  /// No description provided for @premiumOfferingsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading subscription plans from the store...'**
  String get premiumOfferingsLoading;

  /// No description provided for @premiumOfferingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Store subscription plans are unavailable on this device right now.'**
  String get premiumOfferingsUnavailable;

  /// No description provided for @premiumPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumPlanMonthly;

  /// No description provided for @premiumPlanSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get premiumPlanSixMonths;

  /// No description provided for @premiumPlanThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get premiumPlanThreeMonths;

  /// No description provided for @premiumPurchaseAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'You already own an active subscription. Your status has been refreshed.'**
  String get premiumPurchaseAlreadyOwned;

  /// No description provided for @premiumPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase was canceled. You were not charged.'**
  String get premiumPurchaseCancelled;

  /// No description provided for @premiumPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not complete your purchase right now. Please try again.'**
  String get premiumPurchaseFailed;

  /// No description provided for @premiumPurchaseInProgress.
  ///
  /// In en, this message translates to:
  /// **'Another purchase or restore request is already in progress.'**
  String get premiumPurchaseInProgress;

  /// No description provided for @premiumPurchaseNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error while contacting the store. Please check your connection and try again.'**
  String get premiumPurchaseNetworkError;

  /// No description provided for @premiumPurchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is pending store confirmation. Premium will activate automatically once completed.'**
  String get premiumPurchasePending;

  /// No description provided for @premiumPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Meowoirs Premium! Your subscription is active.'**
  String get premiumPurchaseSuccess;

  /// No description provided for @premiumRenewalNotice.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless canceled in your app store account settings according to the store\'s rules before renewal.'**
  String get premiumRenewalNotice;

  /// No description provided for @premiumRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active Premium subscription was found for this store account.'**
  String get premiumRestoreEmpty;

  /// No description provided for @premiumRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to restore purchases right now. Please try again.'**
  String get premiumRestoreFailed;

  /// No description provided for @premiumRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get premiumRestorePurchases;

  /// No description provided for @premiumRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your Meowoirs Premium subscription has been restored.'**
  String get premiumRestoreSuccess;

  /// No description provided for @premiumTransparencyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your cats, memories, notes, and photos always stay locally on your device. Ending a subscription never deletes your saved memories or photos.'**
  String get premiumTransparencyNotice;

  /// Badge showing number of eligible free trial days
  ///
  /// In en, this message translates to:
  /// **'{days}-Day Free Trial'**
  String premiumTrialBadge(int days);

  /// Disclosure explaining free trial duration and post-trial recurring price
  ///
  /// In en, this message translates to:
  /// **'Includes a {days}-day free trial for eligible subscribers, then {price} per billing period unless canceled beforehand.'**
  String premiumTrialBillingDetail(int days, String price);

  /// Thank-you message on the Premium active screen
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting us with the Meowoirs Support Pack! ❤️'**
  String get premiumActiveThanks;

  /// No description provided for @premiumActiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Thank you for helping us keep your cats\' stories safe. Your Premium benefits are now with you.'**
  String get premiumActiveDescription;

  /// No description provided for @premiumActiveBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Premium Benefits'**
  String get premiumActiveBenefitsTitle;

  /// No description provided for @premiumActiveBenefitAdFree.
  ///
  /// In en, this message translates to:
  /// **'Ad-free experience'**
  String get premiumActiveBenefitAdFree;

  /// No description provided for @premiumActiveBenefitInstantAccess.
  ///
  /// In en, this message translates to:
  /// **'Instant access to Premium features'**
  String get premiumActiveBenefitInstantAccess;

  /// No description provided for @premiumActiveBenefitNewFeatures.
  ///
  /// In en, this message translates to:
  /// **'Access to new Premium features as soon as they launch'**
  String get premiumActiveBenefitNewFeatures;

  /// No description provided for @premiumMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership Details'**
  String get premiumMembershipTitle;

  /// No description provided for @premiumDetailPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription plan'**
  String get premiumDetailPlan;

  /// No description provided for @premiumDetailStatus.
  ///
  /// In en, this message translates to:
  /// **'Subscription status'**
  String get premiumDetailStatus;

  /// No description provided for @premiumDetailNextRenewal.
  ///
  /// In en, this message translates to:
  /// **'Next renewal date'**
  String get premiumDetailNextRenewal;

  /// No description provided for @premiumDetailAccessUntil.
  ///
  /// In en, this message translates to:
  /// **'Access ends on'**
  String get premiumDetailAccessUntil;

  /// No description provided for @premiumDetailRenewalPrice.
  ///
  /// In en, this message translates to:
  /// **'Renewal price'**
  String get premiumDetailRenewalPrice;

  /// No description provided for @premiumStatusActiveRenewing.
  ///
  /// In en, this message translates to:
  /// **'Active · Auto-renewing'**
  String get premiumStatusActiveRenewing;

  /// No description provided for @premiumStatusTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial · Auto-renewing'**
  String get premiumStatusTrial;

  /// No description provided for @premiumStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Canceled · Active until the end date'**
  String get premiumStatusCancelled;

  /// No description provided for @premiumStatusNonRenewing.
  ///
  /// In en, this message translates to:
  /// **'Active · Will not auto-renew'**
  String get premiumStatusNonRenewing;

  /// No description provided for @premiumStatusBillingIssue.
  ///
  /// In en, this message translates to:
  /// **'Payment issue · Please check your payment method'**
  String get premiumStatusBillingIssue;

  /// No description provided for @premiumDetailsPartial.
  ///
  /// In en, this message translates to:
  /// **'Some subscription details are not available from the store right now. Tap Manage Subscription for the latest details.'**
  String get premiumDetailsPartial;

  /// Google Play auto-renew disclosure shown on the paywall
  ///
  /// In en, this message translates to:
  /// **'Your subscription renews automatically each billing period unless canceled. Payment is charged to your Google Play account. You can manage or cancel your subscription at any time in your Google Play settings.'**
  String get premiumAutoRenewNoticeGooglePlay;

  /// Free-trial disclosure: trial length, post-trial price, renewal period and when the first charge happens
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial: you won\'t be charged during the trial. The first payment ({price}) is charged to your store account when the trial ends. The subscription then renews {period} at {price} unless canceled.'**
  String premiumTrialDisclosure(int days, String price, String period);

  /// No description provided for @premiumRenewalPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'every month'**
  String get premiumRenewalPeriodMonthly;

  /// No description provided for @premiumRenewalPeriodThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'every 3 months'**
  String get premiumRenewalPeriodThreeMonths;

  /// No description provided for @premiumRenewalPeriodSixMonths.
  ///
  /// In en, this message translates to:
  /// **'every 6 months'**
  String get premiumRenewalPeriodSixMonths;

  /// Optional checkbox text for diagnostics and crash reporting consent
  ///
  /// In en, this message translates to:
  /// **'I allow sending optional technical error and crash reports to help improve app stability. This preference is optional and can be changed at any time.'**
  String get diagnosticsConsentCheckbox;

  /// Settings section header for optional diagnostics and crash reports
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & Crash Reports'**
  String get settingsDiagnosticsSectionTitle;

  /// Settings toggle label for enabling/disabling optional technical error and crash reports
  ///
  /// In en, this message translates to:
  /// **'Optional Technical Error & Crash Reports'**
  String get settingsDiagnosticsToggleTitle;

  /// Description explaining optional diagnostics scope in Settings
  ///
  /// In en, this message translates to:
  /// **'Sends only technical crash and error reports to improve app stability; your cats, memories, and photos are never shared. You can turn this off at any time.'**
  String get settingsDiagnosticsToggleDescription;

  /// No description provided for @collageTitle.
  ///
  /// In en, this message translates to:
  /// **'Collage'**
  String get collageTitle;

  /// No description provided for @collageCreate.
  ///
  /// In en, this message translates to:
  /// **'Create collage'**
  String get collageCreate;

  /// No description provided for @collageMyCollages.
  ///
  /// In en, this message translates to:
  /// **'My collages'**
  String get collageMyCollages;

  /// No description provided for @collageChooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose template'**
  String get collageChooseTemplate;

  /// No description provided for @collageChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get collageChoosePhotos;

  /// No description provided for @collageSelectFromMemories.
  ///
  /// In en, this message translates to:
  /// **'Select from memories'**
  String get collageSelectFromMemories;

  /// No description provided for @collageSelectedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Selected photos'**
  String get collageSelectedPhotos;

  /// No description provided for @collageReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get collageReplacePhoto;

  /// No description provided for @collageRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get collageRemovePhoto;

  /// No description provided for @collageReorderPhotos.
  ///
  /// In en, this message translates to:
  /// **'Reorder photos'**
  String get collageReorderPhotos;

  /// No description provided for @collagePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get collagePreview;

  /// No description provided for @collageSave.
  ///
  /// In en, this message translates to:
  /// **'Save collage'**
  String get collageSave;

  /// No description provided for @collageExportPng.
  ///
  /// In en, this message translates to:
  /// **'Export PNG'**
  String get collageExportPng;

  /// No description provided for @collageShare.
  ///
  /// In en, this message translates to:
  /// **'Share collage'**
  String get collageShare;

  /// No description provided for @collageSaveToGallery.
  ///
  /// In en, this message translates to:
  /// **'Save to gallery'**
  String get collageSaveToGallery;

  /// No description provided for @collageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete collage'**
  String get collageDelete;

  /// No description provided for @collageEmptyArchive.
  ///
  /// In en, this message translates to:
  /// **'Empty archive'**
  String get collageEmptyArchive;

  /// No description provided for @collagePremiumEarlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Premium early access'**
  String get collagePremiumEarlyAccess;

  /// No description provided for @collageComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get collageComingSoon;

  /// No description provided for @collagePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get collagePermissionDenied;

  /// No description provided for @collageExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get collageExportFailed;

  /// No description provided for @collageSharingFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing failed'**
  String get collageSharingFailed;

  /// No description provided for @collageGallerySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Gallery save failed'**
  String get collageGallerySaveFailed;

  /// No description provided for @collageRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get collageRetry;

  /// No description provided for @collageUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get collageUnsavedChanges;

  /// No description provided for @collageDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get collageDiscardChanges;

  /// No description provided for @collageEmptyArchiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your saved cat memory collages will appear here.'**
  String get collageEmptyArchiveSubtitle;

  /// No description provided for @collageDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete collage?'**
  String get collageDeleteConfirmTitle;

  /// No description provided for @collageDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the saved collage from Meowoirs. Your original gallery photos and cat memories will not be deleted.'**
  String get collageDeleteConfirmMessage;

  /// No description provided for @collageUnsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved collage changes. Discard them and leave?'**
  String get collageUnsavedChangesMessage;

  /// No description provided for @collageKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get collageKeepEditing;

  /// No description provided for @collageSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Collage saved'**
  String get collageSavedSuccess;

  /// No description provided for @collageExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'PNG exported'**
  String get collageExportSuccess;

  /// No description provided for @collageGallerySaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get collageGallerySaveSuccess;

  /// No description provided for @collageShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ready to share'**
  String get collageShareSuccess;

  /// No description provided for @collageComingSoonDescription.
  ///
  /// In en, this message translates to:
  /// **'Memory Collage is coming soon. Your cat memories and photos stay safe on your device.'**
  String get collageComingSoonDescription;

  /// No description provided for @collageEarlyAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock Memory Collage now with Meowoirs Premium, or wait until free access opens.'**
  String get collageEarlyAccessDescription;

  /// No description provided for @collageFreeUnlockInDays.
  ///
  /// In en, this message translates to:
  /// **'Free for everyone in {days} days'**
  String collageFreeUnlockInDays(int days);

  /// No description provided for @collageFreeUnlockInHours.
  ///
  /// In en, this message translates to:
  /// **'Free for everyone in {hours} hours'**
  String collageFreeUnlockInHours(int hours);

  /// No description provided for @collageUnlockWithPremium.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get collageUnlockWithPremium;

  /// No description provided for @collageEntitlementLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking subscription status...'**
  String get collageEntitlementLoading;

  /// No description provided for @collageEntitlementError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify subscription status right now. Your saved collages remain safe.'**
  String get collageEntitlementError;

  /// No description provided for @collageReadOnlyArchiveNotice.
  ///
  /// In en, this message translates to:
  /// **'Early access is locked right now. You can still view, share, and save your existing collages.'**
  String get collageReadOnlyArchiveNotice;

  /// No description provided for @collagePhotoCountStatus.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max} photos'**
  String collagePhotoCountStatus(int count, int max);

  /// No description provided for @collagePhotoCountRequirement.
  ///
  /// In en, this message translates to:
  /// **'Select between {min} and {max} photos for this template.'**
  String collagePhotoCountRequirement(int min, int max);

  /// No description provided for @collageTemplateOverflowNotice.
  ///
  /// In en, this message translates to:
  /// **'{count} selected photo(s) do not fit in this template and remain kept in your selection.'**
  String collageTemplateOverflowNotice(int count);

  /// No description provided for @collageFromDeviceGallery.
  ///
  /// In en, this message translates to:
  /// **'Device gallery'**
  String get collageFromDeviceGallery;

  /// No description provided for @collageNoMemoryPhotos.
  ///
  /// In en, this message translates to:
  /// **'No cat memory photos available yet.'**
  String get collageNoMemoryPhotos;

  /// No description provided for @collageBrokenPhotoNotice.
  ///
  /// In en, this message translates to:
  /// **'Some photo files are no longer available on this device.'**
  String get collageBrokenPhotoNotice;

  /// No description provided for @collageSlotTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo slot to replace or remove it.'**
  String get collageSlotTapHint;

  /// No description provided for @collageMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get collageMoveLeft;

  /// No description provided for @collageMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get collageMoveRight;

  /// No description provided for @collageOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get collageOpen;

  /// No description provided for @collageEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get collageEdit;

  /// No description provided for @collageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get collageConfirm;

  /// No description provided for @collageCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get collageCancel;

  /// No description provided for @collageTemplateClassicGrid.
  ///
  /// In en, this message translates to:
  /// **'Classic Grid'**
  String get collageTemplateClassicGrid;

  /// No description provided for @collageTemplateTwoPhoto.
  ///
  /// In en, this message translates to:
  /// **'2 Photos'**
  String get collageTemplateTwoPhoto;

  /// No description provided for @collageTemplateThreePhoto.
  ///
  /// In en, this message translates to:
  /// **'3 Photos'**
  String get collageTemplateThreePhoto;

  /// No description provided for @collageTemplateFourPhotoGrid.
  ///
  /// In en, this message translates to:
  /// **'4-Photo Grid'**
  String get collageTemplateFourPhotoGrid;

  /// No description provided for @collageTemplateFivePhoto.
  ///
  /// In en, this message translates to:
  /// **'5 Photos'**
  String get collageTemplateFivePhoto;

  /// No description provided for @collageTemplateSixPhoto.
  ///
  /// In en, this message translates to:
  /// **'6 Photos'**
  String get collageTemplateSixPhoto;

  /// No description provided for @collageTemplateVerticalStory.
  ///
  /// In en, this message translates to:
  /// **'Vertical Story'**
  String get collageTemplateVerticalStory;

  /// No description provided for @collageTemplatePolaroid.
  ///
  /// In en, this message translates to:
  /// **'Instant Frame'**
  String get collageTemplatePolaroid;

  /// No description provided for @collageTemplateMemoryBoard.
  ///
  /// In en, this message translates to:
  /// **'Memory Board'**
  String get collageTemplateMemoryBoard;

  /// Title for the Memory Collage entry card on the Profile screen
  ///
  /// In en, this message translates to:
  /// **'Memory Collage'**
  String get profileCollageTitle;

  /// Subtitle for the Memory Collage entry card on the Profile screen
  ///
  /// In en, this message translates to:
  /// **'Create custom collages from your photos.'**
  String get profileCollageSubtitle;

  /// Notice shown below the Profile Memory Collage card while the global release date is not yet scheduled
  ///
  /// In en, this message translates to:
  /// **'The 90-day early access period will begin on the release date.'**
  String get profileCollageLaunchPending;

  /// Countdown shown below the Profile Memory Collage card during the 90-day Premium early access period
  ///
  /// In en, this message translates to:
  /// **'Free for everyone in {days}d {hours}h {minutes}m'**
  String profileCollageCountdown(int days, int hours, int minutes);

  /// No description provided for @collageUnlocksInTitle.
  ///
  /// In en, this message translates to:
  /// **'COLLAGE UNLOCKS IN'**
  String get collageUnlocksInTitle;

  /// No description provided for @collageCountdownDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'DAYS'**
  String get collageCountdownDaysLabel;

  /// No description provided for @collageCountdownHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'HOURS'**
  String get collageCountdownHoursLabel;

  /// No description provided for @collageCountdownMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'MINUTES'**
  String get collageCountdownMinutesLabel;

  /// No description provided for @collageCountdownInactiveNotice.
  ///
  /// In en, this message translates to:
  /// **'The public countdown has not started yet. It will begin once the official release is announced, or unlock immediately with Premium.'**
  String get collageCountdownInactiveNotice;

  /// No description provided for @collageLocalUnlockDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlocks in your local time: {dateTime}'**
  String collageLocalUnlockDateLabel(String dateTime);

  /// No description provided for @collagePreviewExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview Examples'**
  String get collagePreviewExamplesTitle;

  /// No description provided for @collagePreviewExamplesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse all 9 templates with example layouts before creating your own.'**
  String get collagePreviewExamplesSubtitle;

  /// No description provided for @collagePreviewModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Preview mode'**
  String get collagePreviewModeBadge;

  /// No description provided for @collageAccessUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Collage Access Unlocked'**
  String get collageAccessUnlockedTitle;

  /// No description provided for @collageFreeAccessInfo.
  ///
  /// In en, this message translates to:
  /// **'Memory Collage is now free for everyone. Exported images from free accounts include MEOWOIRS branding.'**
  String get collageFreeAccessInfo;

  /// No description provided for @collageBrandingSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Branding on Collage'**
  String get collageBrandingSettingTitle;

  /// No description provided for @collageBrandingShow.
  ///
  /// In en, this message translates to:
  /// **'Show branding'**
  String get collageBrandingShow;

  /// No description provided for @collageBrandingHide.
  ///
  /// In en, this message translates to:
  /// **'Hide branding'**
  String get collageBrandingHide;

  /// No description provided for @collageBrandingPremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose whether exported collages include the MEOWOIRS logo and name in a random corner.'**
  String get collageBrandingPremiumDesc;

  /// No description provided for @collageBrandingFreeLockedDesc.
  ///
  /// In en, this message translates to:
  /// **'Exported collages from free accounts always include MEOWOIRS branding. Upgrade to Premium to hide branding.'**
  String get collageBrandingFreeLockedDesc;

  /// No description provided for @settingsCollageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collage'**
  String get settingsCollageSectionTitle;

  /// No description provided for @collageUiCanvas.
  ///
  /// In en, this message translates to:
  /// **'Canvas'**
  String get collageUiCanvas;

  /// No description provided for @collageUiLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get collageUiLayout;

  /// No description provided for @collageUiPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get collageUiPhotos;

  /// No description provided for @collageUiText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get collageUiText;

  /// No description provided for @collageUiStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get collageUiStickers;

  /// No description provided for @collageUiBorder.
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get collageUiBorder;

  /// No description provided for @collageUiPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get collageUiPreview;

  /// No description provided for @collageUiUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get collageUiUndo;

  /// No description provided for @collageUiRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get collageUiRedo;

  /// No description provided for @collageUiSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get collageUiSave;

  /// No description provided for @collageUiExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get collageUiExport;

  /// No description provided for @collageUiDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get collageUiDuplicate;

  /// No description provided for @collageUiFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get collageUiFront;

  /// No description provided for @collageUiForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get collageUiForward;

  /// No description provided for @collageUiBackward.
  ///
  /// In en, this message translates to:
  /// **'Backward'**
  String get collageUiBackward;

  /// No description provided for @collageUiBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get collageUiBack;

  /// No description provided for @collageUiDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get collageUiDelete;

  /// No description provided for @collageUiBlendMode.
  ///
  /// In en, this message translates to:
  /// **'Blend Mode'**
  String get collageUiBlendMode;

  /// No description provided for @collageUiAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get collageUiAddPhotos;

  /// No description provided for @collageUiMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get collageUiMemories;

  /// No description provided for @collageUiReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get collageUiReplace;

  /// No description provided for @collageUiSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get collageUiSwap;

  /// No description provided for @collageUiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get collageUiRemove;

  /// No description provided for @collageUiCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get collageUiCover;

  /// No description provided for @collageUiContain.
  ///
  /// In en, this message translates to:
  /// **'Contain'**
  String get collageUiContain;

  /// No description provided for @collageUiFill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get collageUiFill;

  /// No description provided for @collageUiZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get collageUiZoom;

  /// No description provided for @collageUiRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get collageUiRotate;

  /// No description provided for @collageUiCropTop.
  ///
  /// In en, this message translates to:
  /// **'Crop Top'**
  String get collageUiCropTop;

  /// No description provided for @collageUiCropBottom.
  ///
  /// In en, this message translates to:
  /// **'Crop Bottom'**
  String get collageUiCropBottom;

  /// No description provided for @collageUiCropLeft.
  ///
  /// In en, this message translates to:
  /// **'Crop Left'**
  String get collageUiCropLeft;

  /// No description provided for @collageUiCropRight.
  ///
  /// In en, this message translates to:
  /// **'Crop Right'**
  String get collageUiCropRight;

  /// No description provided for @collageUiBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get collageUiBrightness;

  /// No description provided for @collageUiContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get collageUiContrast;

  /// No description provided for @collageUiSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get collageUiSaturation;

  /// No description provided for @collageUiWarmth.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get collageUiWarmth;

  /// No description provided for @collageUiVignette.
  ///
  /// In en, this message translates to:
  /// **'Vignette'**
  String get collageUiVignette;

  /// No description provided for @collageUiAngle.
  ///
  /// In en, this message translates to:
  /// **'Angle'**
  String get collageUiAngle;

  /// No description provided for @collageUiAddText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get collageUiAddText;

  /// No description provided for @collageUiFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get collageUiFont;

  /// No description provided for @collageUiSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get collageUiSize;

  /// No description provided for @collageUiBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get collageUiBold;

  /// No description provided for @collageUiItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get collageUiItalic;

  /// No description provided for @collageUiAlignLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get collageUiAlignLeft;

  /// No description provided for @collageUiAlignCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get collageUiAlignCenter;

  /// No description provided for @collageUiAlignRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get collageUiAlignRight;

  /// No description provided for @collageUiShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get collageUiShadow;

  /// No description provided for @collageUiOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get collageUiOutline;

  /// No description provided for @collageUiOutlineColor.
  ///
  /// In en, this message translates to:
  /// **'Outline Color'**
  String get collageUiOutlineColor;

  /// No description provided for @collageUiSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get collageUiSolid;

  /// No description provided for @collageUiGradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get collageUiGradient;

  /// No description provided for @collageUiPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get collageUiPattern;

  /// No description provided for @collageUiImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get collageUiImage;

  /// No description provided for @collageUiChooseBackgroundPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose Background Photo'**
  String get collageUiChooseBackgroundPhoto;

  /// No description provided for @collageUiClearImage.
  ///
  /// In en, this message translates to:
  /// **'Clear Image'**
  String get collageUiClearImage;

  /// No description provided for @collageUiCanvasMargin.
  ///
  /// In en, this message translates to:
  /// **'Canvas Margin'**
  String get collageUiCanvasMargin;

  /// No description provided for @collageUiPhotoSpacing.
  ///
  /// In en, this message translates to:
  /// **'Photo Spacing'**
  String get collageUiPhotoSpacing;

  /// No description provided for @collageUiPhotoBorder.
  ///
  /// In en, this message translates to:
  /// **'Photo Border'**
  String get collageUiPhotoBorder;

  /// No description provided for @collageUiPhotoBorderColor.
  ///
  /// In en, this message translates to:
  /// **'Photo Border Color'**
  String get collageUiPhotoBorderColor;

  /// No description provided for @collageUiCornerRadius.
  ///
  /// In en, this message translates to:
  /// **'Corner Radius'**
  String get collageUiCornerRadius;

  /// No description provided for @collageUiEmojiStickers.
  ///
  /// In en, this message translates to:
  /// **'Emoji Stickers'**
  String get collageUiEmojiStickers;

  /// No description provided for @collageUiShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get collageUiShapes;

  /// No description provided for @collageUiShapeColor.
  ///
  /// In en, this message translates to:
  /// **'Shape Color'**
  String get collageUiShapeColor;

  /// No description provided for @collageUiOverlayBlendMode.
  ///
  /// In en, this message translates to:
  /// **'Blend Mode'**
  String get collageUiOverlayBlendMode;

  /// No description provided for @collageUiLayerOrder.
  ///
  /// In en, this message translates to:
  /// **'Layer Order & Actions'**
  String get collageUiLayerOrder;

  /// No description provided for @collageUiTextCardColors.
  ///
  /// In en, this message translates to:
  /// **'Text & Card Colors'**
  String get collageUiTextCardColors;

  /// No description provided for @collageUiTextContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Multilingual Text (Unicode supported)'**
  String get collageUiTextContentLabel;

  /// No description provided for @collageUiBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get collageUiBackground;

  /// No description provided for @collageStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Collage Studio'**
  String get collageStudioTitle;

  /// No description provided for @collageStudioHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Memories, Beautifully Arranged'**
  String get collageStudioHeroTitle;

  /// No description provided for @collageStudioHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore curated editorial styles, then make them yours.'**
  String get collageStudioHeroSubtitle;

  /// No description provided for @collageStudioCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Collage'**
  String get collageStudioCreate;

  /// No description provided for @collageStudioExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore Styles'**
  String get collageStudioExplore;

  /// No description provided for @collageStudioFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured Styles'**
  String get collageStudioFeaturedTitle;

  /// No description provided for @collageStudioToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Studio Tools'**
  String get collageStudioToolsTitle;

  /// No description provided for @collageStudioCatAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get collageStudioCatAll;

  /// No description provided for @collageStudioCatEditorial.
  ///
  /// In en, this message translates to:
  /// **'Editorial'**
  String get collageStudioCatEditorial;

  /// No description provided for @collageStudioCatLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get collageStudioCatLuxury;

  /// No description provided for @collageStudioCatStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get collageStudioCatStory;

  /// No description provided for @collageStudioCatFilm.
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get collageStudioCatFilm;

  /// No description provided for @collageStudioCatMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get collageStudioCatMinimal;

  /// No description provided for @collageStudioCatTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get collageStudioCatTravel;

  /// No description provided for @collageStudioEditDesign.
  ///
  /// In en, this message translates to:
  /// **'Edit This Design'**
  String get collageStudioEditDesign;

  /// No description provided for @collageStudioDetailLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get collageStudioDetailLayout;

  /// No description provided for @collageStudioDetailStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get collageStudioDetailStyle;

  /// No description provided for @collageStudioDetailAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get collageStudioDetailAbout;

  /// No description provided for @collageStudioDetailTechniques.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get collageStudioDetailTechniques;

  /// No description provided for @collageStudioSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Previews use bundled sample photos — your photos stay private.'**
  String get collageStudioSampleNote;

  /// No description provided for @collageStudioGroupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get collageStudioGroupPhoto;

  /// No description provided for @collageStudioGroupText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get collageStudioGroupText;

  /// No description provided for @collageStudioGroupLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get collageStudioGroupLayers;

  /// No description provided for @collageStudioGroupBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get collageStudioGroupBackground;

  /// No description provided for @collageStudioGroupCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get collageStudioGroupCreative;

  /// No description provided for @collageStudioGroupExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get collageStudioGroupExport;

  /// No description provided for @collageCountdownSecondsLabel.
  ///
  /// In en, this message translates to:
  /// **'SECONDS'**
  String get collageCountdownSecondsLabel;

  /// No description provided for @collageGalleryCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'The Grand Reveal'**
  String get collageGalleryCountdownTitle;

  /// No description provided for @collageGalleryFreeDesignBadge.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get collageGalleryFreeDesignBadge;

  /// No description provided for @collageGalleryPremiumDesignBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get collageGalleryPremiumDesignBadge;

  /// No description provided for @collageGalleryAccessHint.
  ///
  /// In en, this message translates to:
  /// **'10 designs are free to edit forever. Premium unlocks the full collection.'**
  String get collageGalleryAccessHint;

  /// No description provided for @premiumUnlockDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Your Creativity'**
  String get premiumUnlockDialogTitle;

  /// No description provided for @premiumUnlockDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock all collage designs and enjoy the complete MEOWOIRS creative experience.'**
  String get premiumUnlockDialogDescription;

  /// No description provided for @premiumUnlockFeatureTemplates.
  ///
  /// In en, this message translates to:
  /// **'All premium collage templates.'**
  String get premiumUnlockFeatureTemplates;

  /// No description provided for @premiumUnlockFeatureLayouts.
  ///
  /// In en, this message translates to:
  /// **'Exclusive creative layouts.'**
  String get premiumUnlockFeatureLayouts;

  /// No description provided for @premiumUnlockFeatureAdFree.
  ///
  /// In en, this message translates to:
  /// **'Ad-free experience.'**
  String get premiumUnlockFeatureAdFree;

  /// No description provided for @premiumUnlockFeatureEarlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Instant access to new features.'**
  String get premiumUnlockFeatureEarlyAccess;

  /// No description provided for @premiumUnlockFeatureBranding.
  ///
  /// In en, this message translates to:
  /// **'Premium branding controls.'**
  String get premiumUnlockFeatureBranding;

  /// No description provided for @premiumUnlockExploreButton.
  ///
  /// In en, this message translates to:
  /// **'Explore Premium'**
  String get premiumUnlockExploreButton;

  /// No description provided for @premiumUnlockLaterButton.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get premiumUnlockLaterButton;

  /// No description provided for @premiumUnlockCountdownCaption.
  ///
  /// In en, this message translates to:
  /// **'Or wait — every design unlocks for free in:'**
  String get premiumUnlockCountdownCaption;

  /// No description provided for @premiumStorekitPreviewBadge.
  ///
  /// In en, this message translates to:
  /// **'StoreKit Preview — prices are simulator test values; purchases are disabled in this preview build.'**
  String get premiumStorekitPreviewBadge;

  /// No description provided for @premiumStorekitPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview build: purchases are disabled. Subscribe works in the App Store release.'**
  String get premiumStorekitPreviewNotice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'nl',
    'pl',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
