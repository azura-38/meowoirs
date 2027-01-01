// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Her kedinin bir hikâyesi var.';

  @override
  String get navHome => 'ANA SAYFA';

  @override
  String get navCats => 'KEDİLER';

  @override
  String get navMemories => 'ANILAR';

  @override
  String get navProfile => 'PROFİL';

  @override
  String get navMyStory => 'Hikâyem';

  @override
  String get fabAddMemory => 'Anı Ekle';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Henüz bir anın yok...';

  @override
  String get homeEmptyDesc =>
      'Kedilerinle paylaştığın küçük anlar, zamanla kendi hikâyene dönüşecek.';

  @override
  String get homeEmptyAddMemory => 'İlk Anını Ekle';

  @override
  String get homeEmptyAddCat => 'İlk Kedini Ekle';

  @override
  String get homeCatsSectionTitle => 'Kedilerin';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kedi hikâyesi',
      one: '1 kedi hikâyesi',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Son Anılar';

  @override
  String get homeRecentMemoriesViewAll => 'Tümünü Gör';

  @override
  String get homeCatsNoMemoriesTitle => 'Kedilerin burada.';

  @override
  String get homeCatsNoMemoriesDesc => 'Onlarla geçirdiğin ilk anıyı sakla.';

  @override
  String get catsTitle => 'Kedilerim';

  @override
  String get catsActionNewCat => 'Yeni Kedi';

  @override
  String get catsSubtitleDefault => 'Hayatına dokunan küçük hikâyeler.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Hayatına dokunan $summary';
  }

  @override
  String get catsFilterAll => 'Tümü';

  @override
  String get catsFilterHome => 'Ev';

  @override
  String get catsFilterStreet => 'Sokak';

  @override
  String get catsEmptyTitle => 'Henüz bir kedin yok.';

  @override
  String get catsEmptyDesc =>
      'Hayatındaki bir kediyi ekleyerek hikâyene başla.';

  @override
  String get catsEmptyAddCat => 'İlk Kedini Ekle';

  @override
  String get catsFilterEmptyHome => 'Henüz bir ev kedisi eklemedin.';

  @override
  String get catsFilterEmptyHomeCta => 'Ev Kedisi Ekle';

  @override
  String get catsFilterEmptyStreet => 'Henüz bir sokak kedisi eklemedin.';

  @override
  String get catsFilterEmptyStreetCta => 'Sokak Kedisi Ekle';

  @override
  String get catsFilterEmptyAll => 'Henüz kedi bulunmuyor.';

  @override
  String get catsFilterEmptyAllCta => 'Kedi Ekle';

  @override
  String get catTypeHome => 'Ev Kedisi';

  @override
  String get catTypeStreet => 'Sokak Kedisi';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anı',
      one: '1 anı',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount ev · $streetCount sokak';
  }

  @override
  String catSummaryTotalOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kedi',
      one: '1 kedi',
    );
    return '$_temp0';
  }

  @override
  String catPhotoContentDescription(String name) {
    return '$name adlı kedinin fotoğrafı';
  }

  @override
  String get addCatTitle => 'Yeni Kedi';

  @override
  String get addCatSubtitle => 'Onun hikâyesi burada başlıyor.';

  @override
  String get editCatTitle => 'Kediyi Düzenle';

  @override
  String get editCatSubtitle => 'Bilgilerini güncelleyin.';

  @override
  String get catNameLabel => 'Kedinin Adı';

  @override
  String get catNameHint => 'Örn. Minnoş';

  @override
  String get catNameRequired => 'Lütfen kedinin adını yazın.';

  @override
  String get catNoteLabel => 'Kişisel Not';

  @override
  String get catNoteHint => 'Bu kedi hakkında küçük bir not...';

  @override
  String get catPhotoLabel => 'Fotoğraf';

  @override
  String get catTypeLabel => 'Kedi Türü';

  @override
  String get catTypeHomeDesc => 'Birlikte yaşadığın dostun';

  @override
  String get catTypeStreetDesc => 'Sokakta karşılaştığın dostun';

  @override
  String get addPhoto => 'Fotoğraf ekle';

  @override
  String get changePhoto => 'Değiştir';

  @override
  String get removePhoto => 'Kaldır';

  @override
  String get addPhotoSemantic => 'Fotoğraf ekle';

  @override
  String get selectedPhotoSemantic => 'Seçilen kedi fotoğrafı';

  @override
  String get changePhotoSemantic => 'Fotoğrafı değiştir';

  @override
  String get removePhotoSemantic => 'Fotoğrafı kaldır';

  @override
  String get memoriesTitle => 'Anılar';

  @override
  String get memoriesSubtitle => 'Hayatındaki küçük anların arşivi.';

  @override
  String get memoriesFilterAll => 'Tümü';

  @override
  String get memoriesEmptyTitle => 'Henüz anı yok.';

  @override
  String get memoriesEmptyDesc =>
      'Kedilerinle paylaştığın küçük anları kaydetmeye başla.';

  @override
  String get memoriesGlobalEmptyTitle => 'Henüz bir anın yok.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Kedilerinle geçirdiğin küçük anlar burada birikecek.';

  @override
  String get memoriesGlobalEmptyCta => 'İlk Anını Ekle';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return '$catName için henüz bir anın yok.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Onunla geçirdiğin küçük bir anı sakla.';

  @override
  String get memoriesFilterEmptyCta => 'Anı Ekle';

  @override
  String get memoriesErrorTitle => 'Anılar yüklenemedi';

  @override
  String get memoriesErrorDesc =>
      'Anılar yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get memoriesErrorRetry => 'Tekrar Dene';

  @override
  String memoriesCardSemantic(String catName) {
    return '$catName ile kaydedilmiş anıyı aç';
  }

  @override
  String get addMemoryTitle => 'Anı Ekle';

  @override
  String get addMemorySubtitle => 'Bugünden küçük bir anı sakla.';

  @override
  String get editMemoryTitle => 'Anı Düzenle';

  @override
  String get editMemorySubtitle => 'Bu anıyı güncelle.';

  @override
  String get memoryNoteLabel => 'Not';

  @override
  String get memoryNoteHint => 'Ne oldu?';

  @override
  String get memoryNoteHintLong =>
      'Bugün ne oldu? Örneğin: Bugün yine pencerenin önünde uyuyakaldı...';

  @override
  String get memoryWhoWith => 'Kiminle?';

  @override
  String get memoryPhotoSectionTitle => 'Bu anı hatırlatan bir fotoğraf';

  @override
  String get memoryWhatHappened => 'Ne oldu?';

  @override
  String get memoryCatMoodSection => 'Onun ruh hâli';

  @override
  String get memoryUserMoodSection => 'Sen nasıl hissettin?';

  @override
  String get memoryWhenSection => 'Ne zaman?';

  @override
  String get memorySaved => 'Kaydedildi ✓';

  @override
  String get memorySelectCat => 'Kedi Seç';

  @override
  String get memoryCatRequired => 'Lütfen bu anı için bir kedi seçin.';

  @override
  String get memoryPhotoLabel => 'Fotoğraf';

  @override
  String get memoryCatMoodLabel => 'Kedinin Ruh Hali';

  @override
  String get memoryUserMoodLabel => 'Senin Ruh Halin';

  @override
  String get memoryDateLabel => 'Tarih';

  @override
  String get memoryTimeLabel => 'Saat';

  @override
  String get memoryDetailTitle => 'Anı Detayı';

  @override
  String get memoryNotFoundTitle => 'Anı bulunamadı';

  @override
  String get memoryNotFoundDesc =>
      'Bu anı artık mevcut değil veya silinmiş olabilir.';

  @override
  String get memoryMoodSectionTitle => 'Ruh Hâli';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Onun hâli: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Senin hissin: $mood';
  }

  @override
  String get catDetailTitle => 'Kedi Hikâyesi';

  @override
  String get catNotFoundTitle => 'Kedi bulunamadı';

  @override
  String get catNotFoundDesc =>
      'Bu hikâye artık mevcut değil veya silinmiş olabilir.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Birlikte biriktirdiğiniz küçük anlar. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero => 'Bu hikâye ilk anısıyla başlayacak.';

  @override
  String get catDetailMemoryCountSingle => '1 küçük anı burada.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count küçük anı burada.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Anılar';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anı kaydedildi',
      one: '1 anı kaydedildi',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'Hikâye daha yeni başlıyor.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Bu kediyle yaşadığın ilk küçük anı burada saklayabilirsin.';

  @override
  String get catDetailEmptyMemoriesCta => 'İlk Anıyı Ekle';

  @override
  String get catDetailActionAddMemory => 'Anı Ekle';

  @override
  String get catDetailNoteTitle => 'Not';

  @override
  String catDetailPhotoSemantic(String name) {
    return '$name fotoğrafı';
  }

  @override
  String get catDetailBackSemantic => 'Kedi detayından geri dön';

  @override
  String get catDetailDeleteSemantic => 'Kediyi sil';

  @override
  String get catDetailEditSemantic => 'Kediyi düzenle';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGreetingPrefix => 'Merhaba';

  @override
  String get profileDefaultTitle => 'Senin Hikâyen';

  @override
  String get profileSubtitle => 'Bu senin Meowoirs\'teki kişisel alanın.';

  @override
  String get profileEditButton => 'Profili Düzenle';

  @override
  String get profileEditDialogTitle => 'Profili Düzenle';

  @override
  String get profileNicknameLabel => 'Takma Adın';

  @override
  String get profileNicknameHint => 'ör. Luna';

  @override
  String get profileSelectAvatar => 'Profil Görseli Seç';

  @override
  String get profileSave => 'Kaydet';

  @override
  String get profileCancel => 'Vazgeç';

  @override
  String get favoriteCatTitle => 'Favori Kedi';

  @override
  String get favoriteCatChange => 'Favori Kediyi Değiştir';

  @override
  String get favoriteCatSelect => 'Favori Kedi Seç';

  @override
  String get favoriteCatEmptyTitle => 'Henüz favori bir kedin yok.';

  @override
  String get favoriteCatEmptyCta => 'İlk Kedini Ekle';

  @override
  String get favoriteCatNoneSelected => 'Henüz bir favori kedi seçilmedi.';

  @override
  String get favoriteCatDialogTitle => 'Favori Kedini Seç';

  @override
  String get myStoryTitle => 'Hikâyem';

  @override
  String get myStorySubtitle =>
      'Sen ve kedilerin arasında biriken küçük anlar.';

  @override
  String get myStoryViewAll => 'Tüm Hikâyeyi Gör';

  @override
  String get myStoryYourStory => 'Senin Meowoirs\'in';

  @override
  String get myStoryCatsSection => 'Kedilerin';

  @override
  String get myStorySeeAll => 'Tümünü Gör';

  @override
  String get myStoryMostRememberedTitle => 'En çok anı biriktirdiğin';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    return '$count anı biriktirildi';
  }

  @override
  String get myStoryRecentMoment => 'Son Anın';

  @override
  String get myStoryBeginningTitle => 'Meowoirs\'teki ilk anın';

  @override
  String get myStoryCompletelyEmptyTitle => 'Burada senin hikâyen başlayacak.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Kedilerinle paylaştığın küçük anlar, zamanla kendi hikâyene dönüşecek.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'İlk Anını Ekle';

  @override
  String get myStoryCompletelyEmptyAddCat => 'İlk Kedini Ekle';

  @override
  String get myStoryPartialEmptyTitle => 'Henüz anlatacak bir anın yok.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Kedilerin burada. Onlarla geçirdiğin ilk küçük anı sakla.';

  @override
  String get myStoryPartialEmptyAddMemory => 'İlk Anını Ekle';

  @override
  String get myStoryErrorTitle => 'Hikâye yüklenemedi';

  @override
  String get myStoryErrorDesc => 'Hikâyeniz yüklenirken bir sorun oluştu.';

  @override
  String get myStoryErrorRetry => 'Tekrar Dene';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, en çok anı biriktirdiğin kedi. $count anı.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Meowoirs\'teki ilk anın: $date';
  }

  @override
  String get statCats => 'Kedi';

  @override
  String get statMemories => 'Anı';

  @override
  String get statHome => 'Ev';

  @override
  String get statStreet => 'Sokak';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsPrivacyLegal => 'Gizlilik ve Yasal';

  @override
  String get settingsPrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get settingsTermsOfService => 'Kullanım Koşulları';

  @override
  String get settingsAdPrivacy => 'Reklam Gizlilik Seçenekleri';

  @override
  String get privacyPendingTitle => 'Bilgi';

  @override
  String get privacyPendingDesc =>
      'Gizlilik Politikamız ve Kullanım Koşullarımız yakında çevrimiçi olarak erişilebilir olacaktır.';

  @override
  String get umpNotRequired =>
      'Reklam gizlilik seçenekleri bölgeniz veya mevcut oturumunuz için gerekli değildir.';

  @override
  String get umpPrivacySubtitle => 'Reklam izinlerini ve tercihlerini yönet';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsAppLanguage => 'Uygulama Dili';

  @override
  String get settingsReachUs => 'Bize Ulaşın';

  @override
  String get reachUsThankYouTitle =>
      'Meowoirs\'u kullandığınız için teşekkürler.';

  @override
  String get reachUsThankYouDesc =>
      'Her küçük anının sizinle birlikte kişisel bir hikâyeye dönüşmesine sevindik.';

  @override
  String get reachUsActionSuggestion => 'Öneri Gönder';

  @override
  String get reachUsActionBug => 'Hata Bildir';

  @override
  String get reachUsActionContact => 'İletişim';

  @override
  String get reachUsNoEmailApp => 'Bu cihazda e-posta uygulaması bulunamadı.';

  @override
  String get settingsApp => 'Uygulama';

  @override
  String versionFormat(String version) {
    return 'Sürüm $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Sürüm $version (Derleme $build)';
  }

  @override
  String get actionEdit => 'Düzenle';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionCancel => 'İptal';

  @override
  String get actionSave => 'Kaydet';

  @override
  String get actionSaveChanges => 'Değişiklikleri Kaydet';

  @override
  String get actionBack => 'Geri';

  @override
  String get actionRetry => 'Tekrar Dene';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get deleteCatTitle => 'Bu kediyi silmek istediğinizden emin misiniz?';

  @override
  String get deleteCatMessage =>
      'Kedi profili silinecektir. Kaydedilmiş anılar korunacaktır.';

  @override
  String get deleteMemoryTitle =>
      'Bu anıyı silmek istediğinizden emin misiniz?';

  @override
  String get deleteMemoryMessage => 'Bu anı kalıcı olarak silinecektir.';

  @override
  String get errorGenericOperation =>
      'İşlem sırasında bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get catSaveError =>
      'Kedi kaydedilirken bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get memorySaveError =>
      'Anı kaydedilirken bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get catDeleteError =>
      'Kedi silinirken bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get memoryDeleteError =>
      'Anı silinirken bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get photoLoadFailed => 'Fotoğraf yüklenemedi';

  @override
  String get legalViewOnline => 'Çevrimiçi Görüntüle';

  @override
  String get legalDocumentClose => 'Kapat';

  @override
  String get legalDataDeletion => 'Veri ve Silme';

  @override
  String get legalThirdParty => 'Üçüncü Taraf Hizmetleri';

  @override
  String get legalAdvertisingConsent => 'Reklam ve Onay';

  @override
  String get legalDisclaimer => 'Yasal Uyarı';

  @override
  String get legalDocumentLoadError => 'Belge yüklenirken bir hata oluştu.';

  @override
  String get legalDocumentRetry => 'Tekrar Dene';

  @override
  String get onboardingSkip => 'ATLA';

  @override
  String get onboardingContinue => 'Devam Et →';

  @override
  String get onboardingStep1Chap => 'CİLT I — BÖLÜM 01';

  @override
  String get onboardingStep1Badge => 'GÜNÜN IŞIĞI';

  @override
  String get onboardingStep1Quote => '«Sessiz bir fısıltı gibi...»';

  @override
  String get onboardingStep1Intro => 'GİRİŞ NOTU';

  @override
  String get onboardingStep1IntroSub => 'AÇILIŞ';

  @override
  String get onboardingStep1Title => 'Her kedinin bir hikâyesi var.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs, kedilerinle paylaştığın küçük anları, fotoğrafları ve hikâyeleri saklamak için kişisel alanın.';

  @override
  String get onboardingStep1FeatureTitle => 'Kişisel Arşivinizi Oluşturun';

  @override
  String get onboardingStep1FeatureDesc =>
      'Fotoğraf, notlar ve küçük anlarla kendi anı arşivinizi oluşturun.';

  @override
  String get onboardingStep1Footer1 => 'MEOWOIRS ARŞİVİ';

  @override
  String get onboardingStep1Footer2 => 'İLK SAYFA';

  @override
  String get onboardingStep2Chap => 'BÖLÜM II — GÜNLÜK PARÇALARI';

  @override
  String get onboardingStep2Title => 'Küçük anları sakla.';

  @override
  String get onboardingStep2Subtitle =>
      'Bir fotoğraf, birkaç kelime ve o anın duygusu.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Sabah Uykusu';

  @override
  String get onboardingStep2Date => '14 Ekim';

  @override
  String get onboardingStep2Mood => 'Huzurlu';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs, sıradan anları unutmak istemeyeceğin küçük hikâyelere dönüştürür.';

  @override
  String get onboardingStep2Footer1 => 'KİŞİSEL ARŞİV';

  @override
  String get onboardingStep2Footer2 => 'KÜÇÜK ANLAR';

  @override
  String get onboardingStep3Chap => 'BÖLÜM III — HİKÂYENDEKİLER';

  @override
  String get onboardingStep3Title => 'Her kedi hikâyende yer alabilir.';

  @override
  String get onboardingStep3Desc =>
      'Evindeki kediden sokakta karşılaştığın bir dosta kadar, hayatına dokunan küçük anları sakla.';

  @override
  String get onboardingStep3HomeBadge => 'EVDE';

  @override
  String get onboardingStep3HomeTitle => 'Evimizin Hikâyesi';

  @override
  String get onboardingStep3StreetBadge => 'SOKAK HİKÂYESİ';

  @override
  String get onboardingStep3StreetTitle => 'Sokağın Ruhu';

  @override
  String get onboardingStep3StreetSubtitle => 'Zeytin — Mahalledeki eski dost';

  @override
  String get onboardingStep3FeatureTitle => 'Evde veya Sokakta';

  @override
  String get onboardingStep3FeatureDesc =>
      'Evindeki ya da sokakta karşılaştığın kedileri kendi hikâyene dahil et.';

  @override
  String get onboardingStep3Footer1 => 'MEOWOIRS ARŞİVİ';

  @override
  String get onboardingStep3Footer2 => 'HER KEDİ';

  @override
  String get onboardingStep4Chap => 'BÖLÜM IV • MAHREMİYET & GÜVEN';

  @override
  String get onboardingStep4Title => 'Hikâyen senin.';

  @override
  String get onboardingStep4Desc =>
      'Anıların ve fotoğrafların cihazında kalır. Meowoirs, bunları kendi sunucularında saklamaz ve hesap veya bulut senkronizasyonu gerektirmez.';

  @override
  String get onboardingStep4FeatureTitle => 'Cihazında Kalır';

  @override
  String get onboardingStep4FeatureDesc =>
      'Kedi profillerin, fotoğrafların, notların ve anıların cihazında yerel olarak saklanır.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Gizlilik Politikası\'nı okudum ve kabul ediyorum.';

  @override
  String get onboardingStep4PrivacyLink => 'Gizlilik Politikası';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Kullanım Koşulları\'nı okudum ve kabul ediyorum.';

  @override
  String get onboardingStep4TermsLink => 'Kullanım Koşulları';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Gizlilik Politikası\'nı ve Kullanım Koşulları\'nı okudum ve kabul ediyorum.';

  @override
  String get onboardingStep4Start => 'Meowoirs\'e Başla →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • KİŞİSEL ARŞİV';

  @override
  String get onboardingLegalOk => 'Tamam';

  @override
  String get avatarDescWarmCat => 'Sıcak turuncu kedi';

  @override
  String get avatarDescSageCat => 'Sakin adaçayı kedi';

  @override
  String get avatarDescLavenderCat => 'Hayalperest lavanta kedi';

  @override
  String get avatarDescCuriousCat => 'Meraklı kedi';

  @override
  String get avatarDescCozyCat => 'Rahat uyuyan kedi';

  @override
  String get avatarDescGentlePaw => 'Nazik pati izi';

  @override
  String get avatarDescStarGazer => 'Yıldız seyreden kedi';

  @override
  String get avatarDescBookCat => 'Kitap sever kedi';

  @override
  String get avatarDescSunlitCat => 'Güneşte dinlenen kedi';

  @override
  String get avatarDescWhiskerHeart => 'Bıyık kalp';

  @override
  String get debugPanelUnlocked => 'Geliştirici paneli açıldı';

  @override
  String get debugOnboardingCompleted => 'Başlangıç Tamamlandı';

  @override
  String get debugAcceptedLegalVersion => 'Kabul Edilen Yasal Sürüm';

  @override
  String get debugResetOnboarding => 'GELİŞTİRİCİ: BAŞLANGIÇ SIFIRLA';

  @override
  String get debugOnboardingResetToast => 'Başlangıç durumu sıfırlandı';

  @override
  String get profileNicknamePlaceholder => 'Örn: Luna';

  @override
  String get favoriteCatSectionTitle => 'Favori Kedim';

  @override
  String get favoriteCatChangeButton => 'Favori Kediyi Değiştir';

  @override
  String get favoriteCatSelectButton => 'Favori Kediyi Seç';

  @override
  String get myStorySectionTitle => 'Benim Hikâyem';

  @override
  String get profileSettingsButton => 'Ayarlar';

  @override
  String get tooltipBack => 'Geri dön';

  @override
  String get semanticsSelected => 'seçildi';

  @override
  String get semanticsNotSelected => 'seçilmedi';

  @override
  String get moodHappy => 'Mutlu';

  @override
  String get moodCurious => 'Meraklı';

  @override
  String get moodSleepy => 'Uykulu';

  @override
  String get moodPlayful => 'Oyuncu';

  @override
  String get moodCalm => 'Sakin';

  @override
  String get moodAffectionate => 'Sevecen';

  @override
  String get moodPeaceful => 'Huzurlu';

  @override
  String get moodNostalgic => 'Özlemli';

  @override
  String get moodJoyful => 'Neşeli';

  @override
  String get moodEmotional => 'Duygusal';

  @override
  String addMemorySelectDate(String date) {
    return 'Tarih seç: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Kedi Ekle';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return '$catName anısı: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Kedilerinle paylaştığın küçük anlar, zamanla kendi hikâyene dönüşecek.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Kedilerin burada. Onlarla geçirdiğin ilk küçük anı sakla.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    return '$catName ile birlikte $count küçük an burada saklanıyor.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return '$catsCount dostunla $memoriesCount küçük an biriktirdin. Evdeki sıcak anlar ve sokakta karşılaştığın küçük hikâyeler bir arada.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return '$catsCount kedinle $memoriesCount küçük an biriktirdin. Zamanla biriken bu anlar senin Meowoirs hikâyeni oluşturuyor.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get legalTitleTermsOfService => 'Kullanım Koşulları';

  @override
  String get legalTitleDataDeletion => 'Veri Silme Politikası';

  @override
  String get legalTitleThirdPartyServices => 'Üçüncü Taraf Hizmetleri';

  @override
  String get legalTitleAdvertisingAndConsent => 'Reklam ve İzin Politikası';

  @override
  String get legalTitleLegalDisclaimer => 'Yasal Uyarı';

  @override
  String get memoriesViewMenuLabel => 'Görünüm';

  @override
  String get memoriesViewMenuSemantic => 'Görünüm seçenekleri';

  @override
  String get memoriesViewModeTiles => 'Döşeme';

  @override
  String get memoriesViewModeLargeIcons => 'Büyük Simgeler';

  @override
  String get memoriesViewModeSmallIcons => 'Küçük Simgeler';

  @override
  String get memoriesViewModeList => 'Liste';

  @override
  String get memoriesViewModeContent => 'İçerik';

  @override
  String get profileTryOtherAppsTitle => 'Diğer Uygulamalarımızı Deneyin';

  @override
  String get profileTryOtherAppsSubtitle => 'LIMANEX uygulamalarını keşfedin';

  @override
  String get profileComingSoonTitle => 'Yakında';

  @override
  String get profileComingSoonSubtitle =>
      'Yakında gelecek özellikleri keşfedin';

  @override
  String get limanexAppsPageTitle => 'Diğer Uygulamalarımızı Deneyin';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'LIMANEX tarafından özenle geliştirildi. Stüdyomuzun diğer özenli uygulamalarını keşfedin.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Tıbbi belgelerinizi düzenleyin, randevularınızı takip edin ve günlük ilaç hatırlatıcılarınızı cihazınızda güvenle yönetin.';

  @override
  String get vitaCaseCtaExplore => 'VitaCase\'i Keşfet';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Mağaza bağlantısı bu cihazda açılamadı.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'VitaCase Önizlemesi';

  @override
  String get comingSoonPageTitle => 'Yakında';

  @override
  String get comingSoonHeaderIntro =>
      'Meowoirs\'i daha da özel hale getirecek yeni özellikler yolda!';

  @override
  String get comingSoonFeature1Title => 'Anı Kolajı';

  @override
  String get comingSoonFeature1Desc =>
      '2–6 fotoğraf ve üç farklı şablon kullanarak isteğe bağlı başlık, tarih ve kedi eşleştirmesiyle güzel anı kolajları oluşturun, düzenleyin, kaydedin, yeniden açın, silin ve dışa aktarın.';

  @override
  String get comingSoonFeature2Title => 'Kedi Hikâyesi';

  @override
  String get comingSoonFeature2Desc =>
      'Bir kedinin anılarını tarih bazlı gezinme, ilk karşılaşmalar ve önemli anlarla kronolojik sırayla bir araya getirin.';

  @override
  String get comingSoonFeature3Title => 'Bu Günün Anısı';

  @override
  String get comingSoonFeature3Desc =>
      'Önceki yıllarda aynı tarihte kaydedilen anıları yeniden keşfedin; eski fotoğrafları ve anlamlı anları tekrar gün yüzüne çıkarın.';

  @override
  String get comingSoonFeature4Title => 'Bizim Hikâyemiz';

  @override
  String get comingSoonFeature4Desc =>
      'Kedinizle tanıştığınız tarihi, anlamlı dönüm noktalarını, seçilmiş fotoğrafları ve özel anıları içeren kişisel bir hikâye sayfası.';

  @override
  String get comingSoonFeature5Title => 'Anı Hatırlatmaları';

  @override
  String get comingSoonFeature5Desc =>
      'Anlamlı anıları yeniden ziyaret etmek için isteğe bağlı yerel hatırlatıcılar, hatırlatma tercihleri ve kontrollü bildirimler.';

  @override
  String get comingSoonFeature6Title => 'Anı Arşivi İyileştirmeleri';

  @override
  String get comingSoonFeature6Desc =>
      'Gelişmiş anı arama, tarih ve kedi filtreleri, favoriler ve daha hızlı arşiv gezinmesi.';

  @override
  String get comingSoonFeature7Title => 'Paylaşılabilir Anı Tasarımları';

  @override
  String get comingSoonFeature7Desc =>
      'Seçilen anıları paylaşmak için daha fazla kolaj düzeni, ek görsel temalar ve hikâye tarzı dışa aktarma formatları.';

  @override
  String get comingSoonFeature8Title => 'Kişisel Arşiv Araçları';

  @override
  String get comingSoonFeature8Desc =>
      'Yerel arşiv dışa aktarma ve geri yükleme seçeneklerini keşfedin; dosya bütünlüğünü, depolama yönetimini ve veri kaybına karşı korumayı güçlendirin.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Gizlilik Politikasını okudum ve kabul ediyorum.';

  @override
  String get legalConsentExitApp => 'Uygulamadan Çık';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Yasal Sürüm $version · Yürürlük: $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Gizlilik Politikamızı ve Kullanım Koşullarımızı güncelledik. Meowoirs\'i kullanmaya devam etmek için lütfen güncellenen belgeleri inceleyip kabul edin.';

  @override
  String get legalConsentGateTitle =>
      'Güncellenmiş Gizlilik Politikası ve Koşullar';

  @override
  String get legalConsentReadDocumentHint => 'Okumak için dokunun';

  @override
  String get legalConsentDeclinedNotice =>
      'Meowoirs uygulamasına erişmek için her iki belgeyi de kabul etmeniz gerekir.';

  @override
  String get legalConsentReviewSectionTitle =>
      'Güncellenen Belgeleri İnceleyin';

  @override
  String get legalConsentAcceptContinue => 'Kabul Et ve Devam Et';

  @override
  String get legalConsentTermsCheckbox =>
      'Kullanım Koşullarını okudum ve kabul ediyorum.';

  @override
  String get legalTitleKvkkNotice => 'KVKK Aydınlatma Metni';

  @override
  String get legalTitleGdprNotice => 'GDPR Gizlilik Bildirimi (AB / AEA / BK)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Yasal Sürüm $version · Yürürlük tarihi: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Meowoirs\'e Dön';

  @override
  String get premiumActiveSubtitle =>
      'Meowoirs\'i desteklediğiniz için teşekkürler. Premium avantajlarınız bu cihazda açık.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium Aktif!';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Premium aboneliğiniz aktif olduğu sürece banner veya geçiş reklamı görmeden Meowoirs kullanın.';

  @override
  String get premiumBenefitAdFreeTitle => 'Reklamsız Deneyim';

  @override
  String get premiumBenefitCollageDesc =>
      'Yakında eklenecek Anı Kolajı özelliği yayınlandığında ek bekleme olmadan hemen erişin.';

  @override
  String get premiumBenefitCollageTitle => 'Anı Kolajı (Yakında)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Mevcut ve eklenecek Premium yeteneklere yayınlandıkları anda erişin.';

  @override
  String get premiumBenefitImmediateTitle => 'Anında Premium Erişimi';

  @override
  String get premiumBenefitsTitle => 'Premium ile Açılanlar';

  @override
  String get premiumBillingMonthly => 'Aylık faturalandırılır';

  @override
  String get premiumBillingSixMonths => '6 ayda bir faturalandırılır';

  @override
  String get premiumBillingThreeMonths => '3 ayda bir faturalandırılır';

  @override
  String get premiumChoosePlanTitle => 'Planınızı Seçin';

  @override
  String premiumCtaStartTrial(int days) {
    return '$days Gün Ücretsiz Dene';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Devam Et • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Abone Ol';

  @override
  String get premiumEntrySubtitle =>
      'Reklamsız deneyim ve gelecek Premium özellikler';

  @override
  String get premiumHeroPill => 'Her kedi sakin bir anı defterini hak eder';

  @override
  String get premiumHeroSubtitle =>
      'Reklamsız bir günlük deneyimi ve Premium özelliklere anında erişim için Meowoirs\'i destekleyin.';

  @override
  String get premiumHeroTitle => 'Hikâyelerinizi Kesintisiz Saklayın';

  @override
  String get premiumManageSubscription => 'Aboneliği Yönet';

  @override
  String get premiumOfferingsLoading =>
      'Abonelik planları mağazadan yükleniyor...';

  @override
  String get premiumOfferingsUnavailable =>
      'Mağaza abonelik planlarına şu anda bu cihazda ulaşılamıyor.';

  @override
  String get premiumPlanMonthly => 'Aylık';

  @override
  String get premiumPlanSixMonths => '6 Aylık';

  @override
  String get premiumPlanThreeMonths => '3 Aylık';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Zaten aktif bir aboneliğiniz bulunuyor. Durumunuz yenilendi.';

  @override
  String get premiumPurchaseCancelled =>
      'Satın alma iptal edildi. Herhangi bir ücret alınmadı.';

  @override
  String get premiumPurchaseFailed =>
      'Satın alma işlemi şu anda tamamlanamadı. Lütfen tekrar deneyin.';

  @override
  String get premiumPurchaseInProgress =>
      'Devam eden başka bir satın alma veya geri yükleme işlemi var.';

  @override
  String get premiumPurchaseNetworkError =>
      'Mağazaya bağlanırken ağ hatası oluştu. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get premiumPurchasePending =>
      'Satın alma işleminiz mağaza onayı bekliyor. Onaylandığında Premium otomatik olarak etkinleşir.';

  @override
  String get premiumPurchaseSuccess =>
      'Meowoirs Premium\'a hoş geldiniz! Aboneliğiniz etkinleştirildi.';

  @override
  String get premiumRenewalNotice =>
      'Abonelikler, yenilenmeden önce mağaza kurallarına göre uygulama mağazası hesap ayarlarınızdan iptal edilmedikçe otomatik olarak yenilenir.';

  @override
  String get premiumRestoreEmpty =>
      'Bu mağaza hesabı için aktif bir Premium abonelik bulunamadı.';

  @override
  String get premiumRestoreFailed =>
      'Satın almalar şu anda geri yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get premiumRestorePurchases => 'Satın Almaları Geri Yükle';

  @override
  String get premiumRestoreSuccess =>
      'Meowoirs Premium aboneliğiniz başarıyla geri yüklendi.';

  @override
  String get premiumTransparencyNotice =>
      'Kedileriniz, anılarınız, notlarınız ve fotoğraflarınız her zaman yalnızca cihazınızda saklanır. Aboneliği sonlandırmak kayıtlı verilerinizi asla silmez.';

  @override
  String premiumTrialBadge(int days) {
    return '$days Gün Ücretsiz Deneme';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Uygun kullanıcılar için $days günlük ücretsiz deneme içerir; önceden iptal edilmezse dönem sonunda $price olarak devam eder.';
  }

  @override
  String get premiumActiveThanks =>
      'Meowoirs Support Pack ile bize destek olduğunuz için teşekkür ederiz! ❤️';

  @override
  String get premiumActiveDescription =>
      'Kedilerinizin hikâyelerini saklamamıza destek olduğunuz için teşekkür ederiz. Premium avantajlarınız artık sizinle.';

  @override
  String get premiumActiveBenefitsTitle => 'Premium Avantajlarınız';

  @override
  String get premiumActiveBenefitAdFree => 'Reklamsız deneyim';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Premium özelliklere anında erişim';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Yeni Premium özelliklere yayınlandıklarında erişim';

  @override
  String get premiumMembershipTitle => 'Üyelik Bilgileri';

  @override
  String get premiumDetailPlan => 'Abonelik planı';

  @override
  String get premiumDetailStatus => 'Abonelik durumu';

  @override
  String get premiumDetailNextRenewal => 'Sonraki yenileme tarihi';

  @override
  String get premiumDetailAccessUntil => 'Erişim bitiş tarihi';

  @override
  String get premiumDetailRenewalPrice => 'Yenileme fiyatı';

  @override
  String get premiumStatusActiveRenewing => 'Aktif · Otomatik yenileniyor';

  @override
  String get premiumStatusTrial => 'Ücretsiz deneme · Otomatik yenileniyor';

  @override
  String get premiumStatusCancelled =>
      'İptal edildi · Bitiş tarihine kadar aktif';

  @override
  String get premiumStatusNonRenewing => 'Aktif · Otomatik yenilenmeyecek';

  @override
  String get premiumStatusBillingIssue =>
      'Ödeme sorunu · Ödeme yönteminizi kontrol edin';

  @override
  String get premiumDetailsPartial =>
      'Bazı abonelik bilgileri şu anda mağazadan alınamadı. Güncel bilgiler için Aboneliği Yönet\'e dokunun.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Aboneliğiniz, iptal edilmediği sürece her fatura döneminde otomatik olarak yenilenir. Ödeme Google Play hesabınız üzerinden tahsil edilir. Aboneliğinizi istediğiniz zaman Google Play ayarlarınızdan yönetebilir veya iptal edebilirsiniz.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return '$days günlük ücretsiz deneme: Deneme süresince ücret alınmaz. İlk ücret ($price), deneme süresi sona erdiğinde mağaza hesabınızdan tahsil edilir. Abonelik iptal edilmediği sürece $period $price olarak yenilenir.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'her ay';

  @override
  String get premiumRenewalPeriodThreeMonths => 'her 3 ayda bir';

  @override
  String get premiumRenewalPeriodSixMonths => 'her 6 ayda bir';

  @override
  String get diagnosticsConsentCheckbox =>
      'Uygulamanın kararlılığını geliştirmemize yardımcı olmak için isteğe bağlı teknik hata ve çökme raporlarının gönderilmesine izin veriyorum. Bu tercih isteğe bağlıdır ve istediğim zaman değiştirilebilir.';

  @override
  String get settingsDiagnosticsSectionTitle => 'Tanılama ve Çökme Raporları';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'İsteğe Bağlı Teknik Hata ve Çökme Raporları';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Uygulamanın kararlılığını geliştirmek için yalnızca teknik çökme ve hata raporları gönderilir; kedileriniz, anılarınız ve fotoğraflarınız asla paylaşılmaz. İstediğiniz zaman kapatabilirsiniz.';

  @override
  String get collageTitle => 'Kolaj';

  @override
  String get collageCreate => 'Kolaj oluştur';

  @override
  String get collageMyCollages => 'Kolajlarım';

  @override
  String get collageChooseTemplate => 'Şablon seç';

  @override
  String get collageChoosePhotos => 'Fotoğraf seç';

  @override
  String get collageSelectFromMemories => 'Anılardan seç';

  @override
  String get collageSelectedPhotos => 'Seçilen fotoğraflar';

  @override
  String get collageReplacePhoto => 'Fotoğrafı değiştir';

  @override
  String get collageRemovePhoto => 'Fotoğrafı kaldır';

  @override
  String get collageReorderPhotos => 'Fotoğrafları sırala';

  @override
  String get collagePreview => 'Önizleme';

  @override
  String get collageSave => 'Kolajı kaydet';

  @override
  String get collageExportPng => 'PNG dışa aktar';

  @override
  String get collageShare => 'Kolajı paylaş';

  @override
  String get collageSaveToGallery => 'Galeriye kaydet';

  @override
  String get collageDelete => 'Kolajı sil';

  @override
  String get collageEmptyArchive => 'Boş arşiv';

  @override
  String get collagePremiumEarlyAccess => 'Premium erken erişim';

  @override
  String get collageComingSoon => 'Yakında';

  @override
  String get collagePermissionDenied => 'İzin reddedildi';

  @override
  String get collageExportFailed => 'Dışa aktarma başarısız';

  @override
  String get collageSharingFailed => 'Paylaşım başarısız';

  @override
  String get collageGallerySaveFailed => 'Galeriye kaydetme başarısız';

  @override
  String get collageRetry => 'Tekrar dene';

  @override
  String get collageUnsavedChanges => 'Kaydedilmemiş değişiklikler';

  @override
  String get collageDiscardChanges => 'Değişiklikleri at';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Kaydettiğiniz kedi anı kolajları burada görünecektir.';

  @override
  String get collageDeleteConfirmTitle => 'Kolaj silinsin mi?';

  @override
  String get collageDeleteConfirmMessage =>
      'Bu işlem kaydedilmiş kolajı Meowoirs\'tan kaldırır. Orijinal galeri fotoğraflarınız ve kedi anılarınız silinmez.';

  @override
  String get collageUnsavedChangesMessage =>
      'Kaydedilmemiş kolaj değişiklikleriniz var. Değişiklikler atılsın mı?';

  @override
  String get collageKeepEditing => 'Düzenlemeye devam et';

  @override
  String get collageSavedSuccess => 'Kolaj kaydedildi';

  @override
  String get collageExportSuccess => 'PNG dışa aktarıldı';

  @override
  String get collageGallerySaveSuccess => 'Galeriye kaydedildi';

  @override
  String get collageShareSuccess => 'Paylaşıma hazır';

  @override
  String get collageComingSoonDescription =>
      'Anı Kolajı yakında geliyor. Kedi anılarınız ve fotoğraflarınız cihazınızda güvende kalır.';

  @override
  String get collageEarlyAccessDescription =>
      'Meowoirs Premium ile Anı Kolajı\'nı şimdi açın veya ücretsiz erişimin açılmasını bekleyin.';

  @override
  String collageFreeUnlockInDays(int days) {
    return '$days gün içinde herkes için ücretsiz';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return '$hours saat içinde herkes için ücretsiz';
  }

  @override
  String get collageUnlockWithPremium => 'Premium ile Aç';

  @override
  String get collageEntitlementLoading => 'Abonelik durumu kontrol ediliyor...';

  @override
  String get collageEntitlementError =>
      'Abonelik durumu şu anda doğrulanamadı. Kayıtlı kolajlarınız güvende kalmaya devam eder.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'Erken erişim şu anda kilitli. Mevcut kolajlarınızı görüntülemeye, paylaşmaya ve galeriye kaydetmeye devam edebilirsiniz.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max fotoğraf';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Bu şablon için $min ile $max arasında fotoğraf seçin.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return 'Seçilen $count fotoğraf bu şablona sığmıyor ve seçiminizde korunuyor.';
  }

  @override
  String get collageFromDeviceGallery => 'Cihaz galerisi';

  @override
  String get collageNoMemoryPhotos =>
      'Henüz seçilebilir kedi anısı fotoğrafı yok.';

  @override
  String get collageBrokenPhotoNotice =>
      'Bazı fotoğraf dosyaları artık bu cihazda bulunamıyor.';

  @override
  String get collageSlotTapHint =>
      'Değiştirmek veya kaldırmak için bir fotoğraf alanına dokunun.';

  @override
  String get collageMoveLeft => 'Öne taşı';

  @override
  String get collageMoveRight => 'Sona taşı';

  @override
  String get collageOpen => 'Aç';

  @override
  String get collageEdit => 'Düzenle';

  @override
  String get collageConfirm => 'Onayla';

  @override
  String get collageCancel => 'İptal';

  @override
  String get collageTemplateClassicGrid => 'Klasik Izgara';

  @override
  String get collageTemplateTwoPhoto => '2 Fotoğraf';

  @override
  String get collageTemplateThreePhoto => '3 Fotoğraf';

  @override
  String get collageTemplateFourPhotoGrid => '4\'lü Izgara';

  @override
  String get collageTemplateFivePhoto => '5 Fotoğraf';

  @override
  String get collageTemplateSixPhoto => '6 Fotoğraf';

  @override
  String get collageTemplateVerticalStory => 'Dikey Hikâye';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Anı Panosu';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Fotoğraflarından özel kolajlar oluştur.';

  @override
  String get profileCollageLaunchPending =>
      '90 günlük erken erişim süresi yayın tarihinde başlayacak.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Herkes için ücretsiz olmasına ${days}g ${hours}s ${minutes}dk';
  }

  @override
  String get collageUnlocksInTitle => 'KOLAJ ERİŞİMİNİN AÇILMASINA';

  @override
  String get collageCountdownDaysLabel => 'GÜN';

  @override
  String get collageCountdownHoursLabel => 'SAAT';

  @override
  String get collageCountdownMinutesLabel => 'DAKİKA';

  @override
  String get collageCountdownInactiveNotice =>
      'Herkese açık geri sayım henüz başlamadı. Resmî sürüm açıklandığında başlayacak ya da Premium ile hemen açabilirsiniz.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Yerel saatinize göre açılış: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Önizleme Örnekleri';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Kendi kolajınızı oluşturmadan önce 9 şablonun tamamını örnek düzenlerle inceleyin.';

  @override
  String get collagePreviewModeBadge => 'Önizleme modu';

  @override
  String get collageAccessUnlockedTitle => 'Kolaj Erişimi Açıldı';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage artık herkes için ücretsiz. Ücretsiz hesaplardan dışa aktarılan görseller MEOWOIRS markalaması içerir.';

  @override
  String get collageBrandingSettingTitle => 'Kolajda Markalama';

  @override
  String get collageBrandingShow => 'Markalamayı göster';

  @override
  String get collageBrandingHide => 'Markalamayı gizle';

  @override
  String get collageBrandingPremiumDesc =>
      'Dışa aktarılan kolajların rastgele bir köşede MEOWOIRS logosu ve adını içerip içermeyeceğini seçin.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Ücretsiz hesaplardan dışa aktarılan kolajlar her zaman MEOWOIRS markalaması içerir. Markalamayı gizlemek için Premium\'a geçin.';

  @override
  String get settingsCollageSectionTitle => 'Kolaj';

  @override
  String get collageUiCanvas => 'Tuval';

  @override
  String get collageUiLayout => 'Düzen';

  @override
  String get collageUiPhotos => 'Fotoğraflar';

  @override
  String get collageUiText => 'Metin';

  @override
  String get collageUiStickers => 'Çıkartmalar';

  @override
  String get collageUiBorder => 'Çerçeve';

  @override
  String get collageUiPreview => 'Önizleme';

  @override
  String get collageUiUndo => 'Geri Al';

  @override
  String get collageUiRedo => 'İleri Al';

  @override
  String get collageUiSave => 'Kaydet';

  @override
  String get collageUiExport => 'Dışa Aktar';

  @override
  String get collageUiDuplicate => 'Çoğalt';

  @override
  String get collageUiFront => 'En Öne';

  @override
  String get collageUiForward => 'İleri';

  @override
  String get collageUiBackward => 'Geri';

  @override
  String get collageUiBack => 'Geri';

  @override
  String get collageUiDelete => 'Sil';

  @override
  String get collageUiBlendMode => 'Karışım Modu';

  @override
  String get collageUiAddPhotos => 'Fotoğraf Ekle';

  @override
  String get collageUiMemories => 'Anılar';

  @override
  String get collageUiReplace => 'Değiştir';

  @override
  String get collageUiSwap => 'Yer Değiştir';

  @override
  String get collageUiRemove => 'Kaldır';

  @override
  String get collageUiCover => 'Doldur';

  @override
  String get collageUiContain => 'Sığdır';

  @override
  String get collageUiFill => 'Kapla';

  @override
  String get collageUiZoom => 'Yakınlaştırma';

  @override
  String get collageUiRotate => 'Döndür';

  @override
  String get collageUiCropTop => 'Üstten Kırp';

  @override
  String get collageUiCropBottom => 'Alttan Kırp';

  @override
  String get collageUiCropLeft => 'Soldan Kırp';

  @override
  String get collageUiCropRight => 'Sağdan Kırp';

  @override
  String get collageUiBrightness => 'Parlaklık';

  @override
  String get collageUiContrast => 'Kontrast';

  @override
  String get collageUiSaturation => 'Doygunluk';

  @override
  String get collageUiWarmth => 'Sıcaklık';

  @override
  String get collageUiVignette => 'Vinyet';

  @override
  String get collageUiAngle => 'Açı';

  @override
  String get collageUiAddText => 'Metin Ekle';

  @override
  String get collageUiFont => 'Yazı Tipi';

  @override
  String get collageUiSize => 'Boyut';

  @override
  String get collageUiBold => 'Kalın';

  @override
  String get collageUiItalic => 'İtalik';

  @override
  String get collageUiAlignLeft => 'Sola';

  @override
  String get collageUiAlignCenter => 'Ortala';

  @override
  String get collageUiAlignRight => 'Sağa';

  @override
  String get collageUiShadow => 'Gölge';

  @override
  String get collageUiOutline => 'Dış Çizgi';

  @override
  String get collageUiOutlineColor => 'Dış Çizgi Rengi';

  @override
  String get collageUiSolid => 'Düz Renk';

  @override
  String get collageUiGradient => 'Gradyan';

  @override
  String get collageUiPattern => 'Desen';

  @override
  String get collageUiImage => 'Görsel';

  @override
  String get collageUiChooseBackgroundPhoto => 'Arka Plan Fotoğrafı Seç';

  @override
  String get collageUiClearImage => 'Görseli Kaldır';

  @override
  String get collageUiCanvasMargin => 'Tuval Kenar Boşluğu';

  @override
  String get collageUiPhotoSpacing => 'Fotoğraf Aralığı';

  @override
  String get collageUiPhotoBorder => 'Fotoğraf Çerçevesi';

  @override
  String get collageUiPhotoBorderColor => 'Çerçeve Rengi';

  @override
  String get collageUiCornerRadius => 'Köşe Yuvarlaklığı';

  @override
  String get collageUiEmojiStickers => 'Emoji Çıkartmaları';

  @override
  String get collageUiShapes => 'Şekiller';

  @override
  String get collageUiShapeColor => 'Şekil Rengi';

  @override
  String get collageUiOverlayBlendMode => 'Karışım Modu';

  @override
  String get collageUiLayerOrder => 'Katman Sırası ve İşlemler';

  @override
  String get collageUiTextCardColors => 'Metin ve Kart Renkleri';

  @override
  String get collageUiTextContentLabel =>
      'Çok Dilli Metin (Unicode desteklenir)';

  @override
  String get collageUiBackground => 'Arka Plan';

  @override
  String get collageStudioTitle => 'Collage Stüdyosu';

  @override
  String get collageStudioHeroTitle => 'Anılarınız, Zarif Bir Düzenle';

  @override
  String get collageStudioHeroSubtitle =>
      'Seçkin editoryal stilleri keşfedin, sonra kendinize uyarlayın.';

  @override
  String get collageStudioCreate => 'Kolaj Oluştur';

  @override
  String get collageStudioExplore => 'Stilleri Keşfet';

  @override
  String get collageStudioFeaturedTitle => 'Öne Çıkan Stiller';

  @override
  String get collageStudioToolsTitle => 'Stüdyo Araçları';

  @override
  String get collageStudioCatAll => 'Tümü';

  @override
  String get collageStudioCatEditorial => 'Editoryal';

  @override
  String get collageStudioCatLuxury => 'Lüks';

  @override
  String get collageStudioCatStory => 'Hikâye';

  @override
  String get collageStudioCatFilm => 'Film';

  @override
  String get collageStudioCatMinimal => 'Minimal';

  @override
  String get collageStudioCatTravel => 'Seyahat';

  @override
  String get collageStudioEditDesign => 'Bu Tasarımı Düzenle';

  @override
  String get collageStudioDetailLayout => 'Düzen';

  @override
  String get collageStudioDetailStyle => 'Stil';

  @override
  String get collageStudioDetailAbout => 'Hakkında';

  @override
  String get collageStudioDetailTechniques => 'Teknikler';

  @override
  String get collageStudioSampleNote =>
      'Önizlemeler pakete dahil örnek fotoğrafları kullanır — fotoğraflarınız gizli kalır.';

  @override
  String get collageStudioGroupPhoto => 'Fotoğraf';

  @override
  String get collageStudioGroupText => 'Metin';

  @override
  String get collageStudioGroupLayers => 'Katmanlar';

  @override
  String get collageStudioGroupBackground => 'Arka Plan';

  @override
  String get collageStudioGroupCreative => 'Yaratıcı';

  @override
  String get collageStudioGroupExport => 'Dışa Aktar';

  @override
  String get collageCountdownSecondsLabel => 'SANİYE';

  @override
  String get collageGalleryCountdownTitle => 'Büyük Tanıtım';

  @override
  String get collageGalleryFreeDesignBadge => 'ÜCRETSİZ';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 tasarım sonsuza kadar ücretsizdir. Premium tüm koleksiyonu açar.';

  @override
  String get premiumUnlockDialogTitle => 'Yaratıcılığını Aç';

  @override
  String get premiumUnlockDialogDescription =>
      'Tüm kolaj tasarımlarının kilidini aç ve MEOWOIRS\'ın eksiksiz yaratıcı deneyiminin tadını çıkar.';

  @override
  String get premiumUnlockFeatureTemplates => 'Tüm premium kolaj şablonları.';

  @override
  String get premiumUnlockFeatureLayouts => 'Özel yaratıcı düzenler.';

  @override
  String get premiumUnlockFeatureAdFree => 'Reklamsız deneyim.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Yeni özelliklere anında erişim.';

  @override
  String get premiumUnlockFeatureBranding =>
      'Premium markalandırma kontrolleri.';

  @override
  String get premiumUnlockExploreButton => 'Premium\'u Keşfet';

  @override
  String get premiumUnlockLaterButton => 'Belki Daha Sonra';

  @override
  String get premiumUnlockCountdownCaption =>
      'Ya da bekle — tüm tasarımlar şu süre sonra ücretsiz açılacak:';

  @override
  String get premiumStorekitPreviewBadge =>
      'StoreKit Önizleme — fiyatlar simülatör test değerleridir; bu önizleme sürümünde satın almalar devre dışıdır.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Önizleme sürümü: satın almalar devre dışı. Abone olma App Store sürümünde çalışır.';
}
