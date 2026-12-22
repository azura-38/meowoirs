// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'すべての猫に物語がある';

  @override
  String get navHome => 'ホーム';

  @override
  String get navCats => '愛猫たち';

  @override
  String get navMemories => '思い出';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get navMyStory => 'マイストーリー';

  @override
  String get fabAddMemory => '思い出を追加';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'まだ思い出がありません...';

  @override
  String get homeEmptyDesc => '猫たちと過ごした小さな瞬間が、やがてあなた自身の物語になります。';

  @override
  String get homeEmptyAddMemory => '最初の思い出を追加';

  @override
  String get homeEmptyAddCat => '最初の猫を追加';

  @override
  String get homeCatsSectionTitle => 'あなたの猫たち';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count匹の猫の物語',
      one: '1匹の猫の物語',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => '最近の思い出';

  @override
  String get homeRecentMemoriesViewAll => 'すべて見る';

  @override
  String get homeCatsNoMemoriesTitle => '猫たちはここにいます。';

  @override
  String get homeCatsNoMemoriesDesc => '一緒に過ごした最初の思い出を残しましょう。';

  @override
  String get catsTitle => '愛猫たち';

  @override
  String get catsActionNewCat => '新しい猫';

  @override
  String get catsSubtitleDefault => 'あなたの暮らしに触れる小さな物語。';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'あなたの暮らしとともに：$summary';
  }

  @override
  String get catsFilterAll => 'すべて';

  @override
  String get catsFilterHome => 'おうち';

  @override
  String get catsFilterStreet => '外';

  @override
  String get catsEmptyTitle => 'まだ猫が登録されていません。';

  @override
  String get catsEmptyDesc => '身近な猫を追加して物語を始めましょう。';

  @override
  String get catsEmptyAddCat => '最初の猫を追加';

  @override
  String get catsFilterEmptyHome => 'おうちの猫はまだ追加されていません。';

  @override
  String get catsFilterEmptyHomeCta => 'おうちの猫を追加';

  @override
  String get catsFilterEmptyStreet => '外の猫はまだ追加されていません。';

  @override
  String get catsFilterEmptyStreetCta => '外の猫を追加';

  @override
  String get catsFilterEmptyAll => '猫が見つかりませんでした。';

  @override
  String get catsFilterEmptyAllCta => '猫を追加';

  @override
  String get catTypeHome => 'おうちの猫';

  @override
  String get catTypeStreet => '外の猫';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の思い出',
      one: '1件の思い出',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return 'おうち $homeCount · 外 $streetCount';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count匹',
      one: '1匹',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return '$nameの写真';
  }

  @override
  String get addCatTitle => '猫を追加';

  @override
  String get addCatSubtitle => 'この子の物語はここから始まります。';

  @override
  String get editCatTitle => '猫を編集';

  @override
  String get editCatSubtitle => '情報を更新する。';

  @override
  String get catNameLabel => '猫の名前';

  @override
  String get catNameHint => '例: ミンノシュ';

  @override
  String get catNameRequired => '猫の名前を入力してください。';

  @override
  String get catNoteLabel => '個人メモ';

  @override
  String get catNoteHint => 'この猫について少し書いてみましょう...';

  @override
  String get catPhotoLabel => '写真';

  @override
  String get catTypeLabel => '猫の種類';

  @override
  String get catTypeHomeDesc => 'おうちで一緒に暮らす仲間';

  @override
  String get catTypeStreetDesc => '外で出会った友だち';

  @override
  String get addPhoto => '写真を追加';

  @override
  String get changePhoto => '変更';

  @override
  String get removePhoto => '削除';

  @override
  String get addPhotoSemantic => '猫の写真を追加';

  @override
  String get selectedPhotoSemantic => '選択された猫の写真';

  @override
  String get changePhotoSemantic => '写真を変更';

  @override
  String get removePhotoSemantic => '写真を削除';

  @override
  String get memoriesTitle => '思い出';

  @override
  String get memoriesSubtitle => '暮らしの中の小さな瞬間のアーカイブ。';

  @override
  String get memoriesFilterAll => 'すべて';

  @override
  String get memoriesEmptyTitle => 'まだ思い出がありません。';

  @override
  String get memoriesEmptyDesc => '猫たちと過ごした小さな瞬間を記録し始めましょう。';

  @override
  String get memoriesGlobalEmptyTitle => 'まだ思い出がありません。';

  @override
  String get memoriesGlobalEmptyDesc => '猫たちと過ごした小さな瞬間がここに集まります。';

  @override
  String get memoriesGlobalEmptyCta => '最初の思い出を追加';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return '$catNameの思い出はまだありません。';
  }

  @override
  String get memoriesFilterEmptyDesc => '一緒に過ごした小さな思い出を保存しましょう。';

  @override
  String get memoriesFilterEmptyCta => '思い出を追加';

  @override
  String get memoriesErrorTitle => '思い出を読み込めませんでした';

  @override
  String get memoriesErrorDesc => '思い出の読み込み中にエラーが発生しました。もう一度お試しください。';

  @override
  String get memoriesErrorRetry => '再試行';

  @override
  String memoriesCardSemantic(String catName) {
    return '$catNameと保存した思い出を開く';
  }

  @override
  String get addMemoryTitle => '思い出を追加';

  @override
  String get addMemorySubtitle => '今日の小さな思い出を残しましょう。';

  @override
  String get editMemoryTitle => '思い出を編集';

  @override
  String get editMemorySubtitle => 'この思い出を更新する。';

  @override
  String get memoryNoteLabel => 'メモ';

  @override
  String get memoryNoteHint => '何がありましたか？';

  @override
  String get memoryNoteHintLong => '今日何がありましたか？例: 今日も窓辺で眠ってしまった...';

  @override
  String get memoryWhoWith => '誰と？';

  @override
  String get memoryPhotoSectionTitle => 'この思い出を思い出す写真';

  @override
  String get memoryWhatHappened => '何がありましたか？';

  @override
  String get memoryCatMoodSection => '猫の気分';

  @override
  String get memoryUserMoodSection => 'あなたの気分';

  @override
  String get memoryWhenSection => 'いつ？';

  @override
  String get memorySaved => '保存済み ✓';

  @override
  String get memorySelectCat => '猫を選択';

  @override
  String get memoryCatRequired => 'この思い出の猫を選択してください。';

  @override
  String get memoryPhotoLabel => '写真';

  @override
  String get memoryCatMoodLabel => '猫の気分';

  @override
  String get memoryUserMoodLabel => 'あなたの気分';

  @override
  String get memoryDateLabel => '日付';

  @override
  String get memoryTimeLabel => '時間';

  @override
  String get memoryDetailTitle => '思い出の詳細';

  @override
  String get memoryNotFoundTitle => '思い出が見つかりません';

  @override
  String get memoryNotFoundDesc => 'この思い出は利用できないか、削除された可能性があります。';

  @override
  String get memoryMoodSectionTitle => '気分';

  @override
  String memoryCatMoodFormat(String mood) {
    return '猫の気分：$mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'あなたの気分：$mood';
  }

  @override
  String get catDetailTitle => '猫の物語';

  @override
  String get catNotFoundTitle => '猫が見つかりません';

  @override
  String get catNotFoundDesc => 'このストーリーは利用できないか、削除された可能性があります。';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return '一緒に積み重ねた小さな瞬間。$memoryText';
  }

  @override
  String get catDetailMemoryCountZero => 'この物語は最初の思い出から始まります。';

  @override
  String get catDetailMemoryCountSingle => 'ここに1つの小さな瞬間があります。';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return 'ここに$countつの小さな瞬間があります。';
  }

  @override
  String get catDetailMemoriesSectionTitle => '思い出';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の思い出を記録',
      one: '1件の思い出を記録',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => '物語はまだ始まったばかりです。';

  @override
  String get catDetailEmptyMemoriesDesc => 'この猫と過ごした最初の小さな瞬間をここに保存できます。';

  @override
  String get catDetailEmptyMemoriesCta => '最初の思い出を追加';

  @override
  String get catDetailActionAddMemory => '思い出を追加';

  @override
  String get catDetailNoteTitle => 'メモ';

  @override
  String catDetailPhotoSemantic(String name) {
    return '$nameの写真';
  }

  @override
  String get catDetailBackSemantic => '猫の詳細から戻る';

  @override
  String get catDetailDeleteSemantic => '猫を削除';

  @override
  String get catDetailEditSemantic => '猫を編集';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get profileGreetingPrefix => 'こんにちは';

  @override
  String get profileDefaultTitle => 'あなたの物語';

  @override
  String get profileSubtitle => 'ここはMeowoirsのあなた専用の空間です。';

  @override
  String get profileEditButton => 'プロフィールを編集';

  @override
  String get profileEditDialogTitle => 'プロフィール編集';

  @override
  String get profileNicknameLabel => 'ニックネーム';

  @override
  String get profileNicknameHint => '例: ルナ';

  @override
  String get profileSelectAvatar => 'アバターを選択';

  @override
  String get profileSave => '保存';

  @override
  String get profileCancel => 'キャンセル';

  @override
  String get favoriteCatTitle => 'お気に入りの猫';

  @override
  String get favoriteCatChange => 'お気に入りの猫を変更';

  @override
  String get favoriteCatSelect => 'お気に入りの猫を選択';

  @override
  String get favoriteCatEmptyTitle => 'まだお気に入りの猫がいません。';

  @override
  String get favoriteCatEmptyCta => '最初の猫を追加';

  @override
  String get favoriteCatNoneSelected => 'お気に入りの猫が選択されていません。';

  @override
  String get favoriteCatDialogTitle => 'お気に入りの猫を選択';

  @override
  String get myStoryTitle => 'マイストーリー';

  @override
  String get myStorySubtitle => 'あなたと猫たちの間に集まった小さな瞬間。';

  @override
  String get myStoryViewAll => 'すべての物語を見る';

  @override
  String get myStoryYourStory => 'あなたのMeowoirs';

  @override
  String get myStoryCatsSection => 'あなたの猫たち';

  @override
  String get myStorySeeAll => 'すべて見る';

  @override
  String get myStoryMostRememberedTitle => '一番思い出が多い猫';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の思い出を記録',
      one: '1件の思い出を記録',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => '最近の瞬間';

  @override
  String get myStoryBeginningTitle => 'Meowoirsでの最初の瞬間';

  @override
  String get myStoryCompletelyEmptyTitle => 'あなたの物語はここから始まります。';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      '猫たちと過ごした小さな瞬間が、時間とともにあなた自身の物語になります。';

  @override
  String get myStoryCompletelyEmptyAddMemory => '最初の思い出を追加';

  @override
  String get myStoryCompletelyEmptyAddCat => '最初の猫を追加';

  @override
  String get myStoryPartialEmptyTitle => 'まだ語る思い出がありません。';

  @override
  String get myStoryPartialEmptySubtitle =>
      '猫たちはここにいます。一緒に過ごした最初の小さな瞬間を保存しましょう。';

  @override
  String get myStoryPartialEmptyAddMemory => '最初の思い出を追加';

  @override
  String get myStoryErrorTitle => 'ストーリーを読み込めませんでした';

  @override
  String get myStoryErrorDesc => 'ストーリーの読み込み中に問題が発生しました。';

  @override
  String get myStoryErrorRetry => '再試行';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName、一番思い出が多い猫。$count件の思い出。';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Meowoirsでの最初の瞬間：$date';
  }

  @override
  String get statCats => '猫たち';

  @override
  String get statMemories => '思い出';

  @override
  String get statHome => 'おうち';

  @override
  String get statStreet => '外の猫';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get themeSystem => 'システム設定';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsPrivacyLegal => 'プライバシーと法的情報';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTermsOfService => '利用規約';

  @override
  String get settingsAdPrivacy => '広告プライバシー設定';

  @override
  String get privacyPendingTitle => 'ご案内';

  @override
  String get privacyPendingDesc => 'プライバシーポリシーおよび利用規約は近日公開予定です。';

  @override
  String get umpNotRequired => '現在の地域またはセッションでは広告プライバシー設定は不要です。';

  @override
  String get umpPrivacySubtitle => '広告の設定と権限を管理する';

  @override
  String get settingsLanguage => 'アプリの言語';

  @override
  String get settingsAppLanguage => 'アプリの言語';

  @override
  String get settingsReachUs => 'お問い合わせ';

  @override
  String get reachUsThankYouTitle => 'Meowoirsをご利用いただきありがとうございます。';

  @override
  String get reachUsThankYouDesc => 'あなたと猫のかけがえのない思い出が物語になることを願っています。';

  @override
  String get reachUsActionSuggestion => 'ご意見・ご提案';

  @override
  String get reachUsActionBug => '不具合を報告';

  @override
  String get reachUsActionContact => 'メッセージを送る';

  @override
  String get reachUsNoEmailApp => 'メールアプリが見つかりませんでした。';

  @override
  String get settingsApp => 'アプリケーション';

  @override
  String versionFormat(String version) {
    return 'バージョン $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'バージョン $version (ビルド $build)';
  }

  @override
  String get actionEdit => '編集';

  @override
  String get actionDelete => '削除';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionSave => '保存';

  @override
  String get actionSaveChanges => '変更を保存';

  @override
  String get actionBack => '戻る';

  @override
  String get actionRetry => '再試行';

  @override
  String get loading => '読み込み中...';

  @override
  String get deleteCatTitle => 'この猫を削除してもよろしいですか？';

  @override
  String get deleteCatMessage => '猫のプロフィールは削除されます。保存された思い出は保持されます。';

  @override
  String get deleteMemoryTitle => 'この思い出を削除してもよろしいですか？';

  @override
  String get deleteMemoryMessage => 'この思い出は完全に削除されます。';

  @override
  String get errorGenericOperation => '操作中にエラーが発生しました。もう一度お試しください。';

  @override
  String get catSaveError => '猫の保存中にエラーが発生しました。もう一度お試しください。';

  @override
  String get memorySaveError => '思い出の保存中にエラーが発生しました。もう一度お試しください。';

  @override
  String get catDeleteError => '猫の削除中にエラーが発生しました。もう一度お試しください。';

  @override
  String get memoryDeleteError => '思い出の削除中にエラーが発生しました。もう一度お試しください。';

  @override
  String get photoLoadFailed => '写真を読み込めませんでした';

  @override
  String get legalViewOnline => 'オンラインで表示';

  @override
  String get legalDocumentClose => '閉じる';

  @override
  String get legalDataDeletion => 'データと削除';

  @override
  String get legalThirdParty => 'サードパーティサービス';

  @override
  String get legalAdvertisingConsent => '広告と同意';

  @override
  String get legalDisclaimer => '免責事項';

  @override
  String get legalDocumentLoadError => '文書を読み込めませんでした。';

  @override
  String get legalDocumentRetry => '再試行';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingContinue => '次へ →';

  @override
  String get onboardingStep1Chap => '第I巻 — 第01章';

  @override
  String get onboardingStep1Badge => '朝の光';

  @override
  String get onboardingStep1Quote => '«静かなささやきのように...»';

  @override
  String get onboardingStep1Intro => 'はじめに';

  @override
  String get onboardingStep1IntroSub => 'オープニング';

  @override
  String get onboardingStep1Title => 'すべての猫には物語があります。';

  @override
  String get onboardingStep1Desc =>
      'Meowoirsは、猫と共有する小さな瞬間、写真、物語を保管するための個人的なスペースです。';

  @override
  String get onboardingStep1FeatureTitle => '個人アーカイブを作成';

  @override
  String get onboardingStep1FeatureDesc => '写真、メモ、小さな瞬間で独自の思い出アーカイブを構築します。';

  @override
  String get onboardingStep1Footer1 => 'MEOWOIRSアーカイブ';

  @override
  String get onboardingStep1Footer2 => '最初のページ';

  @override
  String get onboardingStep2Chap => '第II章 — 日記の断片';

  @override
  String get onboardingStep2Title => '小さな瞬間を保管する。';

  @override
  String get onboardingStep2Subtitle => '写真、いくつかの言葉、そしてその瞬間の気持ち。';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 朝の眠り';

  @override
  String get onboardingStep2Date => '10月14日';

  @override
  String get onboardingStep2Mood => '平和';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirsは、普通の瞬間を忘れたくない小さな物語に変えます。';

  @override
  String get onboardingStep2Footer1 => '個人アーカイブ';

  @override
  String get onboardingStep2Footer2 => '小さな瞬間';

  @override
  String get onboardingStep3Chap => '第III章 — あなたの物語の中で';

  @override
  String get onboardingStep3Title => 'すべての猫があなたの物語の中にいることができます。';

  @override
  String get onboardingStep3Desc =>
      '家にいる猫から道で出会った友達まで、あなたの人生に触れる小さな瞬間を保管してください。';

  @override
  String get onboardingStep3HomeBadge => '家で';

  @override
  String get onboardingStep3HomeTitle => '私たちの家の物語';

  @override
  String get onboardingStep3StreetBadge => 'ストリートストーリー';

  @override
  String get onboardingStep3StreetTitle => 'ストリートの精神';

  @override
  String get onboardingStep3StreetSubtitle => 'オリーブ — 近所の古い友達';

  @override
  String get onboardingStep3FeatureTitle => '家でも街でも';

  @override
  String get onboardingStep3FeatureDesc => 'あなたの家の猫や通りで出会う猫を、あなた自身の物語に含めてください。';

  @override
  String get onboardingStep3Footer1 => 'MEOWOIRSアーカイブ';

  @override
  String get onboardingStep3Footer2 => 'すべての猫';

  @override
  String get onboardingStep4Chap => '第IV章 • プライバシーと信頼';

  @override
  String get onboardingStep4Title => 'あなたの物語はあなたのものです。';

  @override
  String get onboardingStep4Desc =>
      'あなたの思い出と写真はデバイスに残ります。Meowoirsはそれらをサーバーに保存せず、アカウントやクラウド同期も必要ありません。';

  @override
  String get onboardingStep4FeatureTitle => 'デバイスに残ります';

  @override
  String get onboardingStep4FeatureDesc =>
      '猫のプロフィール、写真、メモ、思い出はデバイスにローカルに保存されます。';

  @override
  String get onboardingStep4PrivacyCheckbox => 'プライバシーポリシーを読み、同意します。';

  @override
  String get onboardingStep4PrivacyLink => 'プライバシーポリシー';

  @override
  String get onboardingStep4TermsCheckbox => '利用規約を読み、同意します。';

  @override
  String get onboardingStep4TermsLink => '利用規約';

  @override
  String get onboardingStep4CombinedCheckbox => 'プライバシーポリシーと利用規約を読み、同意します。';

  @override
  String get onboardingStep4Start => 'Meowoirs を始める →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • 個人アーカイブ';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'あたたかい茶トラ猫';

  @override
  String get avatarDescSageCat => '穏やかなセージ猫';

  @override
  String get avatarDescLavenderCat => '夢見るラベンダー猫';

  @override
  String get avatarDescCuriousCat => '好奇心旺盛な猫';

  @override
  String get avatarDescCozyCat => '丸くなって眠る猫';

  @override
  String get avatarDescGentlePaw => 'やさしい肉球';

  @override
  String get avatarDescStarGazer => '星空を見上げる猫';

  @override
  String get avatarDescBookCat => '本と猫';

  @override
  String get avatarDescSunlitCat => 'ひなたぼっこする猫';

  @override
  String get avatarDescWhiskerHeart => 'ひげとハート';

  @override
  String get debugPanelUnlocked => '開発者パネルがロック解除されました';

  @override
  String get debugOnboardingCompleted => 'オンボーディング完了';

  @override
  String get debugAcceptedLegalVersion => '同意された規約バージョン';

  @override
  String get debugResetOnboarding => '開発者：オンボーディングをリセット';

  @override
  String get debugOnboardingResetToast => 'オンボーディング状態をリセットしました';

  @override
  String get profileNicknamePlaceholder => '例: ルナ';

  @override
  String get favoriteCatSectionTitle => 'お気に入りの猫';

  @override
  String get favoriteCatChangeButton => 'お気に入りの猫を変更';

  @override
  String get favoriteCatSelectButton => 'お気に入りの猫を選択';

  @override
  String get myStorySectionTitle => 'マイストーリー';

  @override
  String get profileSettingsButton => '設定';

  @override
  String get tooltipBack => '戻る';

  @override
  String get semanticsSelected => '選択済み';

  @override
  String get semanticsNotSelected => '未選択';

  @override
  String get moodHappy => '嬉しい';

  @override
  String get moodCurious => '好奇心旺盛';

  @override
  String get moodSleepy => '眠い';

  @override
  String get moodPlayful => '遊びたい';

  @override
  String get moodCalm => '穏やか';

  @override
  String get moodAffectionate => '甘えん坊';

  @override
  String get moodPeaceful => '平和';

  @override
  String get moodNostalgic => '懐かしい';

  @override
  String get moodJoyful => '陽気';

  @override
  String get moodEmotional => '感動的';

  @override
  String addMemorySelectDate(String date) {
    return '日付を選択：$date';
  }

  @override
  String get addMemoryCatEmptyAction => '猫を追加';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return '$catNameの思い出：$note';
  }

  @override
  String get storyNarrativeEmpty => '猫たちと過ごした小さな瞬間が、やがてあなた自身の物語になります。';

  @override
  String get storyNarrativeCatsNoMemories =>
      '猫たちはここにいます。一緒に過ごした最初の小さな瞬間を残しましょう。';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countつの小さな瞬間',
      one: '1つの小さな瞬間',
    );
    return '$catNameには$_temp0がここに残されています。';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return '$catsCount匹の仲間と$memoriesCountつの小さな瞬間を集めました。おうちの温かい時間と外の小さな物語が一緒にあります。';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return '$catsCount匹の猫と$memoriesCountつの小さな瞬間を集めました。時間とともに、これらの瞬間があなたのMeowoirsの物語になります。';
  }

  @override
  String get legalTitlePrivacyPolicy => 'プライバシーポリシー';

  @override
  String get legalTitleTermsOfService => '利用規約';

  @override
  String get legalTitleDataDeletion => 'データ削除ポリシー';

  @override
  String get legalTitleThirdPartyServices => 'サードパーティサービス';

  @override
  String get legalTitleAdvertisingAndConsent => '広告と同意に関するポリシー';

  @override
  String get legalTitleLegalDisclaimer => '免責事項';

  @override
  String get memoriesViewMenuLabel => '表示';

  @override
  String get memoriesViewMenuSemantic => '表示オプション';

  @override
  String get memoriesViewModeTiles => '並べて表示';

  @override
  String get memoriesViewModeLargeIcons => '大アイコン';

  @override
  String get memoriesViewModeSmallIcons => '小アイコン';

  @override
  String get memoriesViewModeList => 'リスト';

  @override
  String get memoriesViewModeContent => 'コンテンツ';

  @override
  String get profileTryOtherAppsTitle => '他のアプリを試す';

  @override
  String get profileTryOtherAppsSubtitle => 'LIMANEXの他のアプリをチェック';

  @override
  String get profileComingSoonTitle => '近日公開';

  @override
  String get profileComingSoonSubtitle => '今後の新機能を見る';

  @override
  String get limanexAppsPageTitle => '他のアプリを試す';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'LIMANEXが心を込めて制作しました。当スタジオの他のアプリもぜひご覧ください。';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      '医療書類の整理、通院予定の管理、毎日の服薬リマインダーをデバイス上で安全・プライベートに管理できます。';

  @override
  String get vitaCaseCtaExplore => 'VitaCaseを見る';

  @override
  String get vitaCaseLaunchFallbackMessage => 'このデバイスでストアのリンクを開けませんでした。';

  @override
  String get vitaCasePromoPlaceholderLabel => 'VitaCase プレビュー';

  @override
  String get comingSoonPageTitle => '近日公開';

  @override
  String get comingSoonHeaderIntro => 'Meowoirsをもっと特別なものにするワクワクする新機能が準備中です！';

  @override
  String get comingSoonFeature1Title => '思い出コラージュ';

  @override
  String get comingSoonFeature1Desc =>
      '2〜6枚の写真と3つのテンプレートを使って、タイトル・日付・猫の関連付け付きの素敵なコラージュを作成、編集、保存、再編集、削除、書き出しできます。';

  @override
  String get comingSoonFeature2Title => '猫のタイムライン';

  @override
  String get comingSoonFeature2Desc =>
      '初めての出会いや大切な瞬間など、猫との思い出を日付ナビゲーション付きで時系列にまとめます。';

  @override
  String get comingSoonFeature3Title => 'あの日あの時';

  @override
  String get comingSoonFeature3Desc =>
      '過去の同じ日に保存された思い出を振り返り、懐かしい写真や大切な瞬間にもう一度出会えます。';

  @override
  String get comingSoonFeature4Title => '私たちの物語';

  @override
  String get comingSoonFeature4Desc =>
      '猫と出会った日、大切な節目、お気に入りの写真、特別な思い出をまとめるパーソナルストーリーページです。';

  @override
  String get comingSoonFeature5Title => '思い出リマインダー';

  @override
  String get comingSoonFeature5Desc =>
      '大切な思い出を振り返るための、任意で設定できるローカルリマインダーと控えめな通知機能です。';

  @override
  String get comingSoonFeature6Title => 'アーカイブの改善';

  @override
  String get comingSoonFeature6Desc =>
      '思い出検索の強化、日付や猫での絞り込み、お気に入り登録、よりスムーズなアーカイブ閲覧を実現します。';

  @override
  String get comingSoonFeature7Title => 'シェア用メモリーデザイン';

  @override
  String get comingSoonFeature7Desc =>
      '選んだ思い出をシェアするためのコラージュレイアウト、追加テーマ、ストーリー形式の書き出しフォーマットです。';

  @override
  String get comingSoonFeature8Title => 'パーソナルアーカイブツール';

  @override
  String get comingSoonFeature8Desc =>
      'ローカルアーカイブの書き出しと復元、ファイル整合性の向上、ストレージ管理、データ消失防止機能を提供します。';

  @override
  String get legalConsentPrivacyCheckbox => 'プライバシーポリシーを読み、同意します。';

  @override
  String get legalConsentExitApp => 'アプリを終了';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return '法的文書バージョン $version ・ 発効日 $date';
  }

  @override
  String get legalConsentGateDescription =>
      'プライバシーポリシーおよび利用規約を更新しました。Meowoirsを引き続きご利用いただくには、更新内容をご確認のうえ同意してください。';

  @override
  String get legalConsentGateTitle => 'プライバシーポリシーと利用規約の更新';

  @override
  String get legalConsentReadDocumentHint => 'タップして読む';

  @override
  String get legalConsentDeclinedNotice => 'Meowoirsをご利用いただくには、両方の文書への同意が必要です。';

  @override
  String get legalConsentReviewSectionTitle => '更新された文書を確認する';

  @override
  String get legalConsentAcceptContinue => '同意して続行';

  @override
  String get legalConsentTermsCheckbox => '利用規約を読み、同意します。';

  @override
  String get legalTitleKvkkNotice => 'KVKKプライバシー通知（トルコ語）';

  @override
  String get legalTitleGdprNotice => 'GDPRプライバシー通知（EU・EEA・英国）';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return '法的文書バージョン $version ・ 発効日：$status';
  }

  @override
  String get premiumActiveReturnCta => 'Meowoirsに戻る';

  @override
  String get premiumActiveSubtitle => 'ご支援ありがとうございます。この端末でPremium特典が有効になっています。';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium 有効';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Premium有効期間中はバナー広告やインタースティシャル広告なしでご利用いただけます。';

  @override
  String get premiumBenefitAdFreeTitle => '広告なし体験';

  @override
  String get premiumBenefitCollageDesc => '今後公開される思い出コラージュ機能のリリース後、すぐに利用できます。';

  @override
  String get premiumBenefitCollageTitle => '思い出コラージュ（近日公開）';

  @override
  String get premiumBenefitImmediateDesc =>
      '提供中および今後公開されるPremium機能をリリースと同時にすぐ利用できます。';

  @override
  String get premiumBenefitImmediateTitle => 'Premium機能への即時アクセス';

  @override
  String get premiumBenefitsTitle => 'Premiumの特典';

  @override
  String get premiumBillingMonthly => '毎月請求';

  @override
  String get premiumBillingSixMonths => '6か月ごとに請求';

  @override
  String get premiumBillingThreeMonths => '3か月ごとに請求';

  @override
  String get premiumChoosePlanTitle => 'プランを選択';

  @override
  String premiumCtaStartTrial(int days) {
    return '$days日間無料体験を開始';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return '続ける • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => '登録する';

  @override
  String get premiumEntrySubtitle => '広告非表示・今後のPremium機能';

  @override
  String get premiumHeroPill => 'すべての猫に静かな思い出の居場所を';

  @override
  String get premiumHeroSubtitle =>
      'Meowoirsを支援して、広告なしの快適な日記とPremium機能への即時アクセスを利用できます。';

  @override
  String get premiumHeroTitle => '途切れない猫の物語をそのままに';

  @override
  String get premiumManageSubscription => 'サブスクリプションを管理';

  @override
  String get premiumOfferingsLoading => 'ストアからプランを読み込んでいます...';

  @override
  String get premiumOfferingsUnavailable => '現在この端末ではストアのサブスクリプションプランを利用できません。';

  @override
  String get premiumPlanMonthly => '月額プラン';

  @override
  String get premiumPlanSixMonths => '6か月プラン';

  @override
  String get premiumPlanThreeMonths => '3か月プラン';

  @override
  String get premiumPurchaseAlreadyOwned => 'すでに有効なサブスクリプションをお持ちです。状態を更新しました。';

  @override
  String get premiumPurchaseCancelled => '購入がキャンセルされました。課金は行われていません。';

  @override
  String get premiumPurchaseFailed => '現在購入を完了できませんでした。後ほどもう一度お試しください。';

  @override
  String get premiumPurchaseInProgress => '別の購入または復元処理がすでに進行中です。';

  @override
  String get premiumPurchaseNetworkError =>
      'ストアとの通信中にネットワークエラーが発生しました。接続をご確認のうえ再試行してください。';

  @override
  String get premiumPurchasePending =>
      '購入はストアの確認待ちです。完了するとPremiumが自動的に有効になります。';

  @override
  String get premiumPurchaseSuccess =>
      'Meowoirs Premiumへようこそ！サブスクリプションが有効になりました。';

  @override
  String get premiumRenewalNotice =>
      '更新前にストアの規約に従ってアカウント設定から解約しない限り、サブスクリプションは自動更新されます。';

  @override
  String get premiumRestoreEmpty =>
      'このストアアカウントで有効なPremiumサブスクリプションが見つかりませんでした。';

  @override
  String get premiumRestoreFailed => '現在購入を復元できません。もう一度お試しください。';

  @override
  String get premiumRestorePurchases => '購入を復元';

  @override
  String get premiumRestoreSuccess => 'Meowoirs Premiumのサブスクリプションを復元しました。';

  @override
  String get premiumTransparencyNotice =>
      '猫のプロフィール、思い出、メモ、写真は常にお使いの端末内に保存されます。解約しても保存済みの記録は削除されません。';

  @override
  String premiumTrialBadge(int days) {
    return '$days日間無料トライアル';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return '対象ユーザーには$days日間の無料トライアルが付与され、期間終了後はキャンセルされない限り$priceが請求されます。';
  }

  @override
  String get premiumActiveThanks =>
      'Meowoirs Support Pack でのご支援、本当にありがとうございます！❤️';

  @override
  String get premiumActiveDescription =>
      '猫たちの物語を残すお手伝いをありがとうございます。Premium特典がご利用いただけるようになりました。';

  @override
  String get premiumActiveBenefitsTitle => 'あなたのPremium特典';

  @override
  String get premiumActiveBenefitAdFree => '広告なしの体験';

  @override
  String get premiumActiveBenefitInstantAccess => 'Premium機能にすぐアクセス';

  @override
  String get premiumActiveBenefitNewFeatures => '新しいPremium機能に公開と同時にアクセス';

  @override
  String get premiumMembershipTitle => 'メンバーシップ情報';

  @override
  String get premiumDetailPlan => 'サブスクリプションプラン';

  @override
  String get premiumDetailStatus => 'サブスクリプションの状態';

  @override
  String get premiumDetailNextRenewal => '次回更新日';

  @override
  String get premiumDetailAccessUntil => '利用終了日';

  @override
  String get premiumDetailRenewalPrice => '更新料金';

  @override
  String get premiumStatusActiveRenewing => '有効・自動更新';

  @override
  String get premiumStatusTrial => '無料トライアル中・自動更新';

  @override
  String get premiumStatusCancelled => '解約済み・終了日まで有効';

  @override
  String get premiumStatusNonRenewing => '有効・自動更新なし';

  @override
  String get premiumStatusBillingIssue => '支払いの問題・お支払い方法をご確認ください';

  @override
  String get premiumDetailsPartial =>
      '一部のサブスクリプション情報を現在ストアから取得できません。最新情報は「サブスクリプションを管理」からご確認ください。';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'サブスクリプションは解約しない限り、請求期間ごとに自動更新されます。お支払いはGoogle Playアカウントに請求されます。サブスクリプションはGoogle Playの設定からいつでも管理・解約できます。';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return '$days日間の無料トライアル：トライアル期間中は請求されません。初回料金（$price）はトライアル終了時にストアアカウントに請求されます。その後、解約しない限り$period$priceで自動更新されます。';
  }

  @override
  String get premiumRenewalPeriodMonthly => '毎月';

  @override
  String get premiumRenewalPeriodThreeMonths => '3か月ごとに';

  @override
  String get premiumRenewalPeriodSixMonths => '6か月ごとに';

  @override
  String get diagnosticsConsentCheckbox =>
      'アプリの安定性向上のため、任意の技術的エラーおよびクラッシュレポートの送信を許可します。この設定は任意であり、いつでも変更できます。';

  @override
  String get settingsDiagnosticsSectionTitle => '診断とクラッシュレポート';

  @override
  String get settingsDiagnosticsToggleTitle => '任意の技術的エラーおよびクラッシュレポート';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'アプリの安定性向上のため技術的なクラッシュ・エラーレポートのみを送信します。猫のプロフィール、思い出、写真は一切共有されません。いつでもオフにできます。';

  @override
  String get collageTitle => 'コラージュ';

  @override
  String get collageCreate => 'コラージュを作成';

  @override
  String get collageMyCollages => 'マイコラージュ';

  @override
  String get collageChooseTemplate => 'テンプレートを選択';

  @override
  String get collageChoosePhotos => '写真を選択';

  @override
  String get collageSelectFromMemories => '思い出から選択';

  @override
  String get collageSelectedPhotos => '選択した写真';

  @override
  String get collageReplacePhoto => '写真を置き換える';

  @override
  String get collageRemovePhoto => '写真を削除';

  @override
  String get collageReorderPhotos => '写真を並び替え';

  @override
  String get collagePreview => 'プレビュー';

  @override
  String get collageSave => 'コラージュを保存';

  @override
  String get collageExportPng => 'PNGを書き出す';

  @override
  String get collageShare => 'コラージュを共有';

  @override
  String get collageSaveToGallery => 'ギャラリーに保存';

  @override
  String get collageDelete => 'コラージュを削除';

  @override
  String get collageEmptyArchive => 'アーカイブは空です';

  @override
  String get collagePremiumEarlyAccess => 'Premium早期アクセス';

  @override
  String get collageComingSoon => '近日公開';

  @override
  String get collagePermissionDenied => '権限が拒否されました';

  @override
  String get collageExportFailed => '書き出しに失敗しました';

  @override
  String get collageSharingFailed => '共有に失敗しました';

  @override
  String get collageGallerySaveFailed => 'ギャラリーへの保存に失敗しました';

  @override
  String get collageRetry => '再試行';

  @override
  String get collageUnsavedChanges => '未保存の変更';

  @override
  String get collageDiscardChanges => '変更を破棄';

  @override
  String get collageEmptyArchiveSubtitle => '保存した猫の思い出コラージュがここに表示されます。';

  @override
  String get collageDeleteConfirmTitle => 'コラージュを削除しますか？';

  @override
  String get collageDeleteConfirmMessage =>
      '保存したコラージュをMeowoirsから削除します。元のギャラリー写真や猫の思い出は削除されません。';

  @override
  String get collageUnsavedChangesMessage => '保存されていないコラージュの変更があります。破棄して閉じますか？';

  @override
  String get collageKeepEditing => '編集を続ける';

  @override
  String get collageSavedSuccess => 'コラージュを保存しました';

  @override
  String get collageExportSuccess => 'PNGを書き出しました';

  @override
  String get collageGallerySaveSuccess => 'ギャラリーに保存しました';

  @override
  String get collageShareSuccess => '共有の準備ができました';

  @override
  String get collageComingSoonDescription =>
      '思い出コラージュは近日公開予定です。猫の思い出と写真は端末内に安全に保存されます。';

  @override
  String get collageEarlyAccessDescription =>
      'Meowoirs Premiumで今すぐ思い出コラージュをアンロックするか、無料公開までお待ちください。';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'あと$days日で全員に無料公開';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'あと$hours時間で全員に無料公開';
  }

  @override
  String get collageUnlockWithPremium => 'Premiumでアンロック';

  @override
  String get collageEntitlementLoading => 'サブスクリプション状態を確認中...';

  @override
  String get collageEntitlementError =>
      '現在サブスクリプション状態を確認できませんでした。保存済みコラージュは安全に保持されます。';

  @override
  String get collageReadOnlyArchiveNotice =>
      '現在早期アクセスはロックされています。既存のコラージュの閲覧・共有・ギャラリー保存は引き続き可能です。';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max 枚';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'このテンプレートでは$min〜$max枚の写真を選択してください。';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '選択した写真のうち$count枚はこのテンプレートに収まりませんが、選択リストに保持されます。';
  }

  @override
  String get collageFromDeviceGallery => '端末のギャラリー';

  @override
  String get collageNoMemoryPhotos => '選択できる猫の思い出写真はまだありません。';

  @override
  String get collageBrokenPhotoNotice => '一部の写真ファイルがこの端末で利用できなくなっています。';

  @override
  String get collageSlotTapHint => '写真枠をタップして置き換えまたは削除できます。';

  @override
  String get collageMoveLeft => '前へ移動';

  @override
  String get collageMoveRight => '後ろへ移動';

  @override
  String get collageOpen => '開く';

  @override
  String get collageEdit => '編集';

  @override
  String get collageConfirm => '確定';

  @override
  String get collageCancel => 'キャンセル';

  @override
  String get collageTemplateClassicGrid => 'クラシックグリッド';

  @override
  String get collageTemplateTwoPhoto => '写真2枚';

  @override
  String get collageTemplateThreePhoto => '写真3枚';

  @override
  String get collageTemplateFourPhotoGrid => '4枚グリッド';

  @override
  String get collageTemplateFivePhoto => '写真5枚';

  @override
  String get collageTemplateSixPhoto => '写真6枚';

  @override
  String get collageTemplateVerticalStory => '縦型ストーリー';

  @override
  String get collageTemplatePolaroid => 'インスタントフレーム';

  @override
  String get collageTemplateMemoryBoard => '思い出ボード';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle => '写真からオリジナルのコラージュを作成できます。';

  @override
  String get profileCollageLaunchPending => '90日間の先行アクセス期間はリリース日に開始されます。';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return '全員無料公開まで残り$days日$hours時間$minutes分';
  }

  @override
  String get collageUnlocksInTitle => 'コラージュ公開まで';

  @override
  String get collageCountdownDaysLabel => '日';

  @override
  String get collageCountdownHoursLabel => '時間';

  @override
  String get collageCountdownMinutesLabel => '分';

  @override
  String get collageCountdownInactiveNotice =>
      '公開カウントダウンはまだ開始されていません。公式リリース発表後に開始されるか、Premiumですぐに利用できます。';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return '現地時間での公開予定: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'プレビュー例';

  @override
  String get collagePreviewExamplesSubtitle =>
      '作成する前に9種類すべてのテンプレートとサンプルレイアウトを確認できます。';

  @override
  String get collagePreviewModeBadge => 'プレビューモード';

  @override
  String get collageAccessUnlockedTitle => 'コラージュが利用可能になりました';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collageはどなたでも無料で利用できるようになりました。無料アカウントからの書き出し画像にはMEOWOIRSブランド表示が入ります。';

  @override
  String get collageBrandingSettingTitle => 'コラージュのブランド表示';

  @override
  String get collageBrandingShow => 'ブランドを表示';

  @override
  String get collageBrandingHide => 'ブランドを非表示';

  @override
  String get collageBrandingPremiumDesc =>
      '書き出したコラージュのランダムな隅にMEOWOIRSロゴと名前を入れるかどうかを選択します。';

  @override
  String get collageBrandingFreeLockedDesc =>
      '無料アカウントから書き出すコラージュには常にMEOWOIRSブランド表示が入ります。非表示にするにはPremiumにアップグレードしてください。';

  @override
  String get settingsCollageSectionTitle => 'コラージュ';

  @override
  String get collageUiCanvas => 'キャンバス';

  @override
  String get collageUiLayout => 'レイアウト';

  @override
  String get collageUiPhotos => '写真';

  @override
  String get collageUiText => 'テキスト';

  @override
  String get collageUiStickers => 'ステッカー';

  @override
  String get collageUiBorder => '枠線';

  @override
  String get collageUiPreview => 'プレビュー';

  @override
  String get collageUiUndo => '元に戻す';

  @override
  String get collageUiRedo => 'やり直す';

  @override
  String get collageUiSave => '保存';

  @override
  String get collageUiExport => 'エクスポート';

  @override
  String get collageUiDuplicate => '複製';

  @override
  String get collageUiFront => '最前面へ';

  @override
  String get collageUiForward => '前へ';

  @override
  String get collageUiBackward => '後ろへ';

  @override
  String get collageUiBack => '戻る';

  @override
  String get collageUiDelete => '削除';

  @override
  String get collageUiBlendMode => 'ブレンドモード';

  @override
  String get collageUiAddPhotos => '写真を追加';

  @override
  String get collageUiMemories => '思い出';

  @override
  String get collageUiReplace => '差し替え';

  @override
  String get collageUiSwap => '入れ替え';

  @override
  String get collageUiRemove => '取り除く';

  @override
  String get collageUiCover => 'カバー';

  @override
  String get collageUiContain => '収める';

  @override
  String get collageUiFill => '引き伸ばす';

  @override
  String get collageUiZoom => 'ズーム';

  @override
  String get collageUiRotate => '回転';

  @override
  String get collageUiCropTop => '上をトリミング';

  @override
  String get collageUiCropBottom => '下をトリミング';

  @override
  String get collageUiCropLeft => '左をトリミング';

  @override
  String get collageUiCropRight => '右をトリミング';

  @override
  String get collageUiBrightness => '明るさ';

  @override
  String get collageUiContrast => 'コントラスト';

  @override
  String get collageUiSaturation => '彩度';

  @override
  String get collageUiWarmth => '暖かさ';

  @override
  String get collageUiVignette => '周辺減光';

  @override
  String get collageUiAngle => '角度';

  @override
  String get collageUiAddText => 'テキストを追加';

  @override
  String get collageUiFont => 'フォント';

  @override
  String get collageUiSize => 'サイズ';

  @override
  String get collageUiBold => '太字';

  @override
  String get collageUiItalic => '斜体';

  @override
  String get collageUiAlignLeft => '左寄せ';

  @override
  String get collageUiAlignCenter => '中央寄せ';

  @override
  String get collageUiAlignRight => '右寄せ';

  @override
  String get collageUiShadow => '影';

  @override
  String get collageUiOutline => '輪郭';

  @override
  String get collageUiOutlineColor => '輪郭の色';

  @override
  String get collageUiSolid => '単色';

  @override
  String get collageUiGradient => 'グラデーション';

  @override
  String get collageUiPattern => 'パターン';

  @override
  String get collageUiImage => '画像';

  @override
  String get collageUiChooseBackgroundPhoto => '背景写真を選択';

  @override
  String get collageUiClearImage => '画像を削除';

  @override
  String get collageUiCanvasMargin => 'キャンバスの余白';

  @override
  String get collageUiPhotoSpacing => '写真の間隔';

  @override
  String get collageUiPhotoBorder => '写真の枠線';

  @override
  String get collageUiPhotoBorderColor => '枠線の色';

  @override
  String get collageUiCornerRadius => '角の丸み';

  @override
  String get collageUiEmojiStickers => '絵文字ステッカー';

  @override
  String get collageUiShapes => '図形';

  @override
  String get collageUiShapeColor => '図形の色';

  @override
  String get collageUiOverlayBlendMode => 'ブレンドモード';

  @override
  String get collageUiLayerOrder => 'レイヤーの順序と操作';

  @override
  String get collageUiTextCardColors => 'テキストとカードの色';

  @override
  String get collageUiTextContentLabel => '多言語テキスト（Unicode対応）';

  @override
  String get collageUiBackground => '背景';

  @override
  String get collageStudioTitle => 'コラージュスタジオ';

  @override
  String get collageStudioHeroTitle => '思い出を、美しくまとめて';

  @override
  String get collageStudioHeroSubtitle => '厳選されたエディトリアルスタイルを探索し、自分らしくアレンジ。';

  @override
  String get collageStudioCreate => 'コラージュを作成';

  @override
  String get collageStudioExplore => 'スタイルを見る';

  @override
  String get collageStudioFeaturedTitle => '注目のスタイル';

  @override
  String get collageStudioToolsTitle => 'スタジオツール';

  @override
  String get collageStudioCatAll => 'すべて';

  @override
  String get collageStudioCatEditorial => 'エディトリアル';

  @override
  String get collageStudioCatLuxury => 'ラグジュアリー';

  @override
  String get collageStudioCatStory => 'ストーリー';

  @override
  String get collageStudioCatFilm => 'フィルム';

  @override
  String get collageStudioCatMinimal => 'ミニマル';

  @override
  String get collageStudioCatTravel => 'トラベル';

  @override
  String get collageStudioEditDesign => 'このデザインを編集';

  @override
  String get collageStudioDetailLayout => 'レイアウト';

  @override
  String get collageStudioDetailStyle => 'スタイル';

  @override
  String get collageStudioDetailAbout => '概要';

  @override
  String get collageStudioDetailTechniques => 'テクニック';

  @override
  String get collageStudioSampleNote =>
      'プレビューには同梱のサンプル写真を使用します — あなたの写真は非公開のままです。';

  @override
  String get collageStudioGroupPhoto => '写真';

  @override
  String get collageStudioGroupText => 'テキスト';

  @override
  String get collageStudioGroupLayers => 'レイヤー';

  @override
  String get collageStudioGroupBackground => '背景';

  @override
  String get collageStudioGroupCreative => 'クリエイティブ';

  @override
  String get collageStudioGroupExport => '書き出し';

  @override
  String get collageCountdownSecondsLabel => '秒';

  @override
  String get collageGalleryCountdownTitle => 'グランド・リビール';

  @override
  String get collageGalleryFreeDesignBadge => '無料';

  @override
  String get collageGalleryPremiumDesignBadge => 'プレミアム';

  @override
  String get collageGalleryAccessHint =>
      '10のデザインはいつでも無料で編集できます。プレミアムですべてのコレクションを解放。';

  @override
  String get premiumUnlockDialogTitle => '創造力を解き放つ';

  @override
  String get premiumUnlockDialogDescription =>
      'すべてのコラージュデザインをアンロックして、MEOWOIRSの完全なクリエイティブ体験を楽しもう。';

  @override
  String get premiumUnlockFeatureTemplates => 'すべてのプレミアムコラージュテンプレート。';

  @override
  String get premiumUnlockFeatureLayouts => '限定クリエイティブレイアウト。';

  @override
  String get premiumUnlockFeatureAdFree => '広告なしの体験。';

  @override
  String get premiumUnlockFeatureEarlyAccess => '新機能への即時アクセス。';

  @override
  String get premiumUnlockFeatureBranding => 'プレミアムブランディング設定。';

  @override
  String get premiumUnlockExploreButton => 'プレミアムを見る';

  @override
  String get premiumUnlockLaterButton => 'また後で';

  @override
  String get premiumUnlockCountdownCaption =>
      'または待つ — すべてのデザインは以下の時間後に無料で解放されます：';

  @override
  String get premiumStorekitPreviewBadge =>
      'StoreKitプレビュー — 価格はシミュレータのテスト値です。このプレビュービルドでは購入できません。';

  @override
  String get premiumStorekitPreviewNotice =>
      'プレビュービルド：購入は無効です。App Store版ではサブスクライブできます。';
}
