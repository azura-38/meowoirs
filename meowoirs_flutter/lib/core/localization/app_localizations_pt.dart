// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Meowoirs';

  @override
  String get tagline => 'Cada gato tem uma história';

  @override
  String get navHome => 'Início';

  @override
  String get navCats => 'Meus Gatos';

  @override
  String get navMemories => 'Memórias';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navMyStory => 'Minha História';

  @override
  String get fabAddMemory => 'Adicionar memória';

  @override
  String get homeTitle => 'Meowoirs';

  @override
  String get homeEmptyTitle => 'Você ainda não tem lembranças...';

  @override
  String get homeEmptyDesc =>
      'Os pequenos momentos que você compartilha com seus gatos acabarão se tornando sua própria história.';

  @override
  String get homeEmptyAddMemory => 'Adicionar sua primeira lembrança';

  @override
  String get homeEmptyAddCat => 'Adicionar seu primeiro gato';

  @override
  String get homeCatsSectionTitle => 'Seus gatos';

  @override
  String homeCatsSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histórias de gatos',
      one: '1 história de gato',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentMemoriesTitle => 'Lembranças recentes';

  @override
  String get homeRecentMemoriesViewAll => 'Ver tudo';

  @override
  String get homeCatsNoMemoriesTitle => 'Seus gatos estão aqui.';

  @override
  String get homeCatsNoMemoriesDesc =>
      'Guarde a primeira lembrança que você compartilha com eles.';

  @override
  String get catsTitle => 'Meus gatos';

  @override
  String get catsActionNewCat => 'Novo gato';

  @override
  String get catsSubtitleDefault => 'Pequenas histórias que tocam a sua vida.';

  @override
  String catsSubtitleWithSummary(String summary) {
    return 'Na sua vida: $summary';
  }

  @override
  String get catsFilterAll => 'Todos';

  @override
  String get catsFilterHome => 'Casa';

  @override
  String get catsFilterStreet => 'Rua';

  @override
  String get catsEmptyTitle => 'Você ainda não tem um gato.';

  @override
  String get catsEmptyDesc =>
      'Comece sua história adicionando um gato da sua vida.';

  @override
  String get catsEmptyAddCat => 'Adicionar seu primeiro gato';

  @override
  String get catsFilterEmptyHome => 'Você ainda não adicionou um gato de casa.';

  @override
  String get catsFilterEmptyHomeCta => 'Adicionar gato de casa';

  @override
  String get catsFilterEmptyStreet =>
      'Você ainda não adicionou um gato de rua.';

  @override
  String get catsFilterEmptyStreetCta => 'Adicionar gato de rua';

  @override
  String get catsFilterEmptyAll => 'Nenhum gato encontrado.';

  @override
  String get catsFilterEmptyAllCta => 'Adicionar gato';

  @override
  String get catTypeHome => 'Gato de casa';

  @override
  String get catTypeStreet => 'Gato de rua';

  @override
  String catCardMemoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembranças',
      one: '1 lembrança',
    );
    return '$_temp0';
  }

  @override
  String catSummaryHomeAndStreet(int homeCount, int streetCount) {
    return '$homeCount em casa · $streetCount de rua';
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
  String get addCatTitle => 'Adicionar gato';

  @override
  String get addCatSubtitle => 'A história dele começa aqui.';

  @override
  String get editCatTitle => 'Editar gato';

  @override
  String get editCatSubtitle => 'Atualize os detalhes.';

  @override
  String get catNameLabel => 'Nome do gato';

  @override
  String get catNameHint => 'ex. Minnoş';

  @override
  String get catNameRequired => 'Por favor, insira o nome do gato.';

  @override
  String get catNoteLabel => 'Nota pessoal';

  @override
  String get catNoteHint => 'Um pouco sobre este gato...';

  @override
  String get catPhotoLabel => 'Foto';

  @override
  String get catTypeLabel => 'Tipo de gato';

  @override
  String get catTypeHomeDesc => 'Seu companheiro em casa';

  @override
  String get catTypeStreetDesc => 'Seu amigo da rua';

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get changePhoto => 'Alterar';

  @override
  String get removePhoto => 'Remover';

  @override
  String get addPhotoSemantic => 'Adicionar foto do gato';

  @override
  String get selectedPhotoSemantic => 'Foto do gato selecionada';

  @override
  String get changePhotoSemantic => 'Alterar foto';

  @override
  String get removePhotoSemantic => 'Remover foto';

  @override
  String get memoriesTitle => 'Lembranças';

  @override
  String get memoriesSubtitle => 'Arquivo de pequenos momentos da sua vida.';

  @override
  String get memoriesFilterAll => 'Todos';

  @override
  String get memoriesEmptyTitle => 'Ainda não há lembranças.';

  @override
  String get memoriesEmptyDesc =>
      'Comece a registrar os pequenos momentos que você compartilha com seus gatos.';

  @override
  String get memoriesGlobalEmptyTitle => 'Você ainda não tem lembranças.';

  @override
  String get memoriesGlobalEmptyDesc =>
      'Pequenos momentos passados com seus gatos se reunirão aqui.';

  @override
  String get memoriesGlobalEmptyCta => 'Adicionar sua primeira lembrança';

  @override
  String memoriesFilterEmptyTitle(String catName) {
    return 'Ainda não há lembranças para $catName.';
  }

  @override
  String get memoriesFilterEmptyDesc =>
      'Guarde uma pequena lembrança vivida com ele.';

  @override
  String get memoriesFilterEmptyCta => 'Adicionar lembrança';

  @override
  String get memoriesErrorTitle => 'Não foi possível carregar as memórias';

  @override
  String get memoriesErrorDesc =>
      'Ocorreu um erro ao carregar as memórias. Tente novamente.';

  @override
  String get memoriesErrorRetry => 'Tentar novamente';

  @override
  String memoriesCardSemantic(String catName) {
    return 'Abrir lembrança salva com $catName';
  }

  @override
  String get addMemoryTitle => 'Adicionar lembrança';

  @override
  String get addMemorySubtitle => 'Guarde uma pequena lembrança de hoje.';

  @override
  String get editMemoryTitle => 'Editar memória';

  @override
  String get editMemorySubtitle => 'Atualize esta memória.';

  @override
  String get memoryNoteLabel => 'Nota';

  @override
  String get memoryNoteHint => 'O que aconteceu?';

  @override
  String get memoryNoteHintLong =>
      'O que aconteceu hoje? ex. Dormiu perto da janela novamente hoje...';

  @override
  String get memoryWhoWith => 'Com quem?';

  @override
  String get memoryPhotoSectionTitle =>
      'Uma foto que lembre você deste momento';

  @override
  String get memoryWhatHappened => 'O que aconteceu?';

  @override
  String get memoryCatMoodSection => 'O humor dele';

  @override
  String get memoryUserMoodSection => 'Como você se sentiu?';

  @override
  String get memoryWhenSection => 'Quando?';

  @override
  String get memorySaved => 'Salvo ✓';

  @override
  String get memorySelectCat => 'Selecionar gato';

  @override
  String get memoryCatRequired =>
      'Por favor, selecione um gato para esta memória.';

  @override
  String get memoryPhotoLabel => 'Foto';

  @override
  String get memoryCatMoodLabel => 'Humor do gato';

  @override
  String get memoryUserMoodLabel => 'Seu humor';

  @override
  String get memoryDateLabel => 'Data';

  @override
  String get memoryTimeLabel => 'Hora';

  @override
  String get memoryDetailTitle => 'Detalhe da memória';

  @override
  String get memoryNotFoundTitle => 'Lembrança não encontrada';

  @override
  String get memoryNotFoundDesc =>
      'Esta lembrança não está mais disponível ou pode ter sido excluída.';

  @override
  String get memoryMoodSectionTitle => 'Humor';

  @override
  String memoryCatMoodFormat(String mood) {
    return 'Humor dele: $mood';
  }

  @override
  String memoryUserMoodFormat(String mood) {
    return 'Seu humor: $mood';
  }

  @override
  String get catDetailTitle => 'História do gato';

  @override
  String get catNotFoundTitle => 'Gato não encontrado';

  @override
  String get catNotFoundDesc =>
      'Esta história não está mais disponível ou pode ter sido excluída.';

  @override
  String catDetailStorySubtitle(String memoryText) {
    return 'Pequenos momentos que vocês compartilharam juntos. $memoryText';
  }

  @override
  String get catDetailMemoryCountZero =>
      'Esta história começará com sua primeira lembrança.';

  @override
  String get catDetailMemoryCountSingle => '1 pequeno momento aqui.';

  @override
  String catDetailMemoryCountMultiple(int count) {
    return '$count pequenos momentos aqui.';
  }

  @override
  String get catDetailMemoriesSectionTitle => 'Lembranças';

  @override
  String catDetailMemoriesSectionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembranças registradas',
      one: '1 lembrança registrada',
    );
    return '$_temp0';
  }

  @override
  String get catDetailEmptyMemoriesTitle => 'A história está apenas começando.';

  @override
  String get catDetailEmptyMemoriesDesc =>
      'Você pode salvar aqui o primeiro pequeno momento compartilhado com este gato.';

  @override
  String get catDetailEmptyMemoriesCta => 'Adicionar primeira lembrança';

  @override
  String get catDetailActionAddMemory => 'Adicionar lembrança';

  @override
  String get catDetailNoteTitle => 'Nota';

  @override
  String catDetailPhotoSemantic(String name) {
    return 'Foto de $name';
  }

  @override
  String get catDetailBackSemantic => 'Voltar dos detalhes do gato';

  @override
  String get catDetailDeleteSemantic => 'Excluir gato';

  @override
  String get catDetailEditSemantic => 'Editar gato';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileGreetingPrefix => 'Olá';

  @override
  String get profileDefaultTitle => 'Sua História';

  @override
  String get profileSubtitle => 'Este é o seu espaço pessoal no Meowoirs.';

  @override
  String get profileEditButton => 'Editar Perfil';

  @override
  String get profileEditDialogTitle => 'Editar Perfil';

  @override
  String get profileNicknameLabel => 'Apelido';

  @override
  String get profileNicknameHint => 'ex. Luna';

  @override
  String get profileSelectAvatar => 'Escolher Avatar';

  @override
  String get profileSave => 'Salvar';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get favoriteCatTitle => 'Gato favorito';

  @override
  String get favoriteCatChange => 'Alterar gato favorito';

  @override
  String get favoriteCatSelect => 'Selecionar gato favorito';

  @override
  String get favoriteCatEmptyTitle => 'Você ainda não tem um gato favorito.';

  @override
  String get favoriteCatEmptyCta => 'Adicionar Primeiro Gato';

  @override
  String get favoriteCatNoneSelected => 'Nenhum gato favorito selecionado.';

  @override
  String get favoriteCatDialogTitle => 'Selecionar Gato Favorito';

  @override
  String get myStoryTitle => 'Minha História';

  @override
  String get myStorySubtitle =>
      'Pequenos momentos reunidos entre você e seus gatos.';

  @override
  String get myStoryViewAll => 'Ver História Completa';

  @override
  String get myStoryYourStory => 'Seu Meowoirs';

  @override
  String get myStoryCatsSection => 'Seus gatos';

  @override
  String get myStorySeeAll => 'Ver tudo';

  @override
  String get myStoryMostRememberedTitle => 'Mais lembrado';

  @override
  String myStoryMostRememberedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembranças registradas',
      one: '1 lembrança registrada',
    );
    return '$_temp0';
  }

  @override
  String get myStoryRecentMoment => 'Momento recente';

  @override
  String get myStoryBeginningTitle => 'Seu primeiro momento no Meowoirs';

  @override
  String get myStoryCompletelyEmptyTitle => 'Sua história começará aqui.';

  @override
  String get myStoryCompletelyEmptySubtitle =>
      'Os pequenos momentos compartilhados com seus gatos se transformarão na sua própria história com o tempo.';

  @override
  String get myStoryCompletelyEmptyAddMemory => 'Adicionar primeira lembrança';

  @override
  String get myStoryCompletelyEmptyAddCat => 'Adicionar primeiro gato';

  @override
  String get myStoryPartialEmptyTitle => 'Nenhuma lembrança para contar ainda.';

  @override
  String get myStoryPartialEmptySubtitle =>
      'Seus gatos estão aqui. Salve o primeiro pequeno momento compartilhado com eles.';

  @override
  String get myStoryPartialEmptyAddMemory => 'Adicionar primeira lembrança';

  @override
  String get myStoryErrorTitle => 'Não foi possível carregar a história';

  @override
  String get myStoryErrorDesc =>
      'Ocorreu um problema ao carregar a sua história.';

  @override
  String get myStoryErrorRetry => 'Tentar novamente';

  @override
  String myStoryMostRememberedSemantic(String catName, int count) {
    return '$catName, gato mais lembrado. $count lembranças.';
  }

  @override
  String myStoryBeginningSemantic(String date) {
    return 'Seu primeiro momento no Meowoirs: $date';
  }

  @override
  String get statCats => 'Gatos';

  @override
  String get statMemories => 'Memórias';

  @override
  String get statHome => 'Casa';

  @override
  String get statStreet => 'Rua';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsPrivacyLegal => 'Privacidade e Legal';

  @override
  String get settingsPrivacyPolicy => 'Política de Privacidade';

  @override
  String get settingsTermsOfService => 'Termos de Serviço';

  @override
  String get settingsAdPrivacy => 'Privacidade de Anúncios';

  @override
  String get privacyPendingTitle => 'Informação';

  @override
  String get privacyPendingDesc =>
      'Nossa política de privacidade e termos estarão disponíveis online em breve.';

  @override
  String get umpNotRequired =>
      'Opções de privacidade de anúncios não são necessárias na sua região.';

  @override
  String get umpPrivacySubtitle =>
      'Gerencie suas preferências e permissões de anúncios';

  @override
  String get settingsLanguage => 'Idioma do Aplicativo';

  @override
  String get settingsAppLanguage => 'Idioma do aplicativo';

  @override
  String get settingsReachUs => 'Fale Conosco';

  @override
  String get reachUsThankYouTitle => 'Obrigado por usar o Meowoirs.';

  @override
  String get reachUsThankYouDesc =>
      'Ficamos felizes que cada pequena memória se torne uma história com você.';

  @override
  String get reachUsActionSuggestion => 'Enviar Sugestão';

  @override
  String get reachUsActionBug => 'Relatar Erro';

  @override
  String get reachUsActionContact => 'Escreva para Nós';

  @override
  String get reachUsNoEmailApp =>
      'Nenhum aplicativo de e-mail encontrado neste dispositivo.';

  @override
  String get settingsApp => 'Aplicativo';

  @override
  String versionFormat(String version) {
    return 'Versão $version';
  }

  @override
  String versionBuildFormat(String version, int build) {
    return 'Versão $version (Build $build)';
  }

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionSaveChanges => 'Salvar alterações';

  @override
  String get actionBack => 'Voltar';

  @override
  String get actionRetry => 'Tentar novamente';

  @override
  String get loading => 'Carregando...';

  @override
  String get deleteCatTitle => 'Tem certeza de que deseja excluir este gato?';

  @override
  String get deleteCatMessage =>
      'O perfil do gato será excluído. As memórias salvas serão preservadas.';

  @override
  String get deleteMemoryTitle =>
      'Tem certeza de que deseja excluir esta memória?';

  @override
  String get deleteMemoryMessage =>
      'Esta memória será excluída permanentemente.';

  @override
  String get errorGenericOperation =>
      'Ocorreu um erro durante a operação. Tente novamente.';

  @override
  String get catSaveError =>
      'Ocorreu um erro ao salvar o gato. Tente novamente.';

  @override
  String get memorySaveError =>
      'Ocorreu um erro ao salvar a lembrança. Tente novamente.';

  @override
  String get catDeleteError =>
      'Ocorreu um erro ao excluir o gato. Tente novamente.';

  @override
  String get memoryDeleteError =>
      'Ocorreu um erro ao excluir a lembrança. Tente novamente.';

  @override
  String get photoLoadFailed => 'Não foi possível carregar a foto';

  @override
  String get legalViewOnline => 'Ver online';

  @override
  String get legalDocumentClose => 'Fechar';

  @override
  String get legalDataDeletion => 'Dados e Exclusão';

  @override
  String get legalThirdParty => 'Serviços de Terceiros';

  @override
  String get legalAdvertisingConsent => 'Publicidade e Consentimento';

  @override
  String get legalDisclaimer => 'Aviso Legal';

  @override
  String get legalDocumentLoadError => 'Não foi possível carregar o documento.';

  @override
  String get legalDocumentRetry => 'Tentar novamente';

  @override
  String get onboardingSkip => 'PULAR';

  @override
  String get onboardingContinue => 'Continuar →';

  @override
  String get onboardingStep1Chap => 'VOLUME I — CAPÍTULO 01';

  @override
  String get onboardingStep1Badge => 'LUZ DA MANHÃ';

  @override
  String get onboardingStep1Quote => '«Como um sussurro silencioso...»';

  @override
  String get onboardingStep1Intro => 'NOTA INTRODUTÓRIA';

  @override
  String get onboardingStep1IntroSub => 'ABERTURA';

  @override
  String get onboardingStep1Title => 'Cada gato tem uma história.';

  @override
  String get onboardingStep1Desc =>
      'Meowoirs é o seu espaço pessoal para guardar os pequenos momentos, fotos e histórias que você compartilha com seus gatos.';

  @override
  String get onboardingStep1FeatureTitle => 'Crie seu Arquivo Pessoal';

  @override
  String get onboardingStep1FeatureDesc =>
      'Construa seu próprio arquivo de memórias com fotos, notas e pequenos momentos.';

  @override
  String get onboardingStep1Footer1 => 'ARQUIVO MEOWOIRS';

  @override
  String get onboardingStep1Footer2 => 'PRIMEIRA PÁGINA';

  @override
  String get onboardingStep2Chap => 'CAPÍTULO II — FRAGMENTOS DE DIÁRIO';

  @override
  String get onboardingStep2Title => 'Guarde os pequenos momentos.';

  @override
  String get onboardingStep2Subtitle =>
      'Uma foto, algumas palavras e o sentimento daquele momento.';

  @override
  String get onboardingStep2Badge1 => 'ANNO. 128';

  @override
  String get onboardingStep2Badge2 => '08:45 Sono Matinal';

  @override
  String get onboardingStep2Date => '14 de Outubro';

  @override
  String get onboardingStep2Mood => 'Pacífico';

  @override
  String get onboardingStep2EditorialText =>
      'Meowoirs transforma momentos comuns em pequenas histórias que você não vai querer esquecer.';

  @override
  String get onboardingStep2Footer1 => 'ARQUIVO PESSOAL';

  @override
  String get onboardingStep2Footer2 => 'PEQUENOS MOMENTOS';

  @override
  String get onboardingStep3Chap => 'CAPÍTULO III — NA SUA HISTÓRIA';

  @override
  String get onboardingStep3Title => 'Cada gato pode estar na sua história.';

  @override
  String get onboardingStep3Desc =>
      'Desde o gato na sua casa até um amigo que conheceu na rua, guarde os pequenos momentos que tocam a sua vida.';

  @override
  String get onboardingStep3HomeBadge => 'EM CASA';

  @override
  String get onboardingStep3HomeTitle => 'A História da Nossa Casa';

  @override
  String get onboardingStep3StreetBadge => 'HISTÓRIA DE RUA';

  @override
  String get onboardingStep3StreetTitle => 'Espírito da Rua';

  @override
  String get onboardingStep3StreetSubtitle => 'Olive — Velho amigo do bairro';

  @override
  String get onboardingStep3FeatureTitle => 'Em Casa ou na Rua';

  @override
  String get onboardingStep3FeatureDesc =>
      'Inclua os gatos da sua casa ou aqueles que você encontra na rua na sua própria história.';

  @override
  String get onboardingStep3Footer1 => 'ARQUIVO MEOWOIRS';

  @override
  String get onboardingStep3Footer2 => 'CADA GATO';

  @override
  String get onboardingStep4Chap => 'CAPÍTULO IV • PRIVACIDADE E CONFIANÇA';

  @override
  String get onboardingStep4Title => 'A sua história é sua.';

  @override
  String get onboardingStep4Desc =>
      'As suas memórias e fotos permanecem no seu dispositivo. O Meowoirs não as armazena nos seus servidores e não requer uma conta ou sincronização na nuvem.';

  @override
  String get onboardingStep4FeatureTitle => 'Permanece no seu Dispositivo';

  @override
  String get onboardingStep4FeatureDesc =>
      'Os seus perfis de gatos, fotos, notas e memórias são armazenados localmente no seu dispositivo.';

  @override
  String get onboardingStep4PrivacyCheckbox =>
      'Li e concordo com a Política de Privacidade.';

  @override
  String get onboardingStep4PrivacyLink => 'Política de Privacidade';

  @override
  String get onboardingStep4TermsCheckbox =>
      'Li e concordo com os Termos de Serviço.';

  @override
  String get onboardingStep4TermsLink => 'Termos de Serviço';

  @override
  String get onboardingStep4CombinedCheckbox =>
      'Li e concordo com a Política de Privacidade e os Termos de Serviço.';

  @override
  String get onboardingStep4Start => 'Iniciar Meowoirs →';

  @override
  String get onboardingStep4Footer => 'MEOWOIRS • ARQUIVO PESSOAL';

  @override
  String get onboardingLegalOk => 'OK';

  @override
  String get avatarDescWarmCat => 'Gato laranja acolhedor';

  @override
  String get avatarDescSageCat => 'Gato sálvia sereno';

  @override
  String get avatarDescLavenderCat => 'Gato lavanda sonhador';

  @override
  String get avatarDescCuriousCat => 'Gato curioso';

  @override
  String get avatarDescCozyCat => 'Gato dormindo aconchegante';

  @override
  String get avatarDescGentlePaw => 'Patinha gentil';

  @override
  String get avatarDescStarGazer => 'Gato olhando as estrelas';

  @override
  String get avatarDescBookCat => 'Gato leitor';

  @override
  String get avatarDescSunlitCat => 'Gato ao sol';

  @override
  String get avatarDescWhiskerHeart => 'Coração com bigodes';

  @override
  String get debugPanelUnlocked => 'Painel de desenvolvedor desbloqueado';

  @override
  String get debugOnboardingCompleted => 'Apresentação concluída';

  @override
  String get debugAcceptedLegalVersion => 'Versão legal aceita';

  @override
  String get debugResetOnboarding => 'DESENVOLVEDOR: REINICIAR APRESENTAÇÃO';

  @override
  String get debugOnboardingResetToast => 'Status de apresentação redefinido';

  @override
  String get profileNicknamePlaceholder => 'ex: Luna';

  @override
  String get favoriteCatSectionTitle => 'Gato Favorito';

  @override
  String get favoriteCatChangeButton => 'Alterar Gato Favorito';

  @override
  String get favoriteCatSelectButton => 'Escolher Gato Favorito';

  @override
  String get myStorySectionTitle => 'Minha História';

  @override
  String get profileSettingsButton => 'Configurações';

  @override
  String get tooltipBack => 'Voltar';

  @override
  String get semanticsSelected => 'selecionado';

  @override
  String get semanticsNotSelected => 'não selecionado';

  @override
  String get moodHappy => 'Feliz';

  @override
  String get moodCurious => 'Curioso';

  @override
  String get moodSleepy => 'Sonolento';

  @override
  String get moodPlayful => 'Brincalhão';

  @override
  String get moodCalm => 'Calmo';

  @override
  String get moodAffectionate => 'Carinhoso';

  @override
  String get moodPeaceful => 'Tranquilo';

  @override
  String get moodNostalgic => 'Nostálgico';

  @override
  String get moodJoyful => 'Alegre';

  @override
  String get moodEmotional => 'Emocionado';

  @override
  String addMemorySelectDate(String date) {
    return 'Selecionar data: $date';
  }

  @override
  String get addMemoryCatEmptyAction => 'Adicionar gato';

  @override
  String memoryCatNoteLabel(String catName, String note) {
    return 'Lembrança de $catName: $note';
  }

  @override
  String get storyNarrativeEmpty =>
      'Os pequenos momentos que você compartilha com seus gatos acabarão se tornando sua própria história.';

  @override
  String get storyNarrativeCatsNoMemories =>
      'Seus gatos estão aqui. Guarde o primeiro pequeno momento que você compartilha com eles.';

  @override
  String storyNarrativeSingleCat(String catName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pequenos momentos guardados',
      one: '1 pequeno momento guardado',
    );
    return '$catName tem $_temp0 aqui.';
  }

  @override
  String storyNarrativeHomeAndStreet(int memoriesCount, int catsCount) {
    return 'Você reuniu $memoriesCount pequenos momentos com $catsCount amigos. Momentos acolhedores em casa e pequenas histórias de rua juntos.';
  }

  @override
  String storyNarrativeGeneral(int memoriesCount, int catsCount) {
    return 'Você reuniu $memoriesCount pequenos momentos com $catsCount gatos. Com o tempo, esses momentos formam a sua história Meowoirs.';
  }

  @override
  String get legalTitlePrivacyPolicy => 'Política de Privacidade';

  @override
  String get legalTitleTermsOfService => 'Termos de Serviço';

  @override
  String get legalTitleDataDeletion => 'Política de Exclusão de Dados';

  @override
  String get legalTitleThirdPartyServices => 'Serviços de Terceiros';

  @override
  String get legalTitleAdvertisingAndConsent => 'Publicidade e Consentimento';

  @override
  String get legalTitleLegalDisclaimer => 'Aviso Legal';

  @override
  String get memoriesViewMenuLabel => 'Visualização';

  @override
  String get memoriesViewMenuSemantic => 'Opções de visualização';

  @override
  String get memoriesViewModeTiles => 'Mosaicos';

  @override
  String get memoriesViewModeLargeIcons => 'Ícones grandes';

  @override
  String get memoriesViewModeSmallIcons => 'Ícones pequenos';

  @override
  String get memoriesViewModeList => 'Lista';

  @override
  String get memoriesViewModeContent => 'Conteúdo';

  @override
  String get profileTryOtherAppsTitle =>
      'Experimente nossos outros aplicativos';

  @override
  String get profileTryOtherAppsSubtitle =>
      'Descubra mais aplicativos da LIMANEX';

  @override
  String get profileComingSoonTitle => 'Em breve';

  @override
  String get profileComingSoonSubtitle => 'Veja os próximos recursos';

  @override
  String get limanexAppsPageTitle => 'Experimente nossos outros aplicativos';

  @override
  String get limanexStudioBadge => 'LIMANEX STUDIO';

  @override
  String get limanexStudioWelcome =>
      'Criado com carinho pela LIMANEX. Descubra outros aplicativos cuidadosamente desenvolvidos pelo nosso estúdio.';

  @override
  String get vitaCaseAppName => 'VitaCase';

  @override
  String get vitaCaseTagline => 'Your Personal Health & Wellness Companion';

  @override
  String get vitaCaseDescription =>
      'Organize seus documentos médicos, acompanhe consultas e gerencie lembretes diários de medicamentos com privacidade no seu dispositivo.';

  @override
  String get vitaCaseCtaExplore => 'Explorar VitaCase';

  @override
  String get vitaCaseLaunchFallbackMessage =>
      'Não foi possível abrir o link da loja neste dispositivo.';

  @override
  String get vitaCasePromoPlaceholderLabel => 'Prévia do VitaCase';

  @override
  String get comingSoonPageTitle => 'Em breve';

  @override
  String get comingSoonHeaderIntro =>
      'Novos recursos incríveis estão a caminho para tornar o Meowoirs ainda mais especial!';

  @override
  String get comingSoonFeature1Title => 'Colagem de memórias';

  @override
  String get comingSoonFeature1Desc =>
      'Crie, edite, salve, reabra, exclua e exporte belas colagens de memórias usando de 2 a 6 fotos e três modelos, com título, data e gato associado opcionais.';

  @override
  String get comingSoonFeature2Title => 'Linha do tempo do gato';

  @override
  String get comingSoonFeature2Desc =>
      'Reúna as memórias de um gato em ordem cronológica, com navegação por data, primeiros encontros e momentos importantes.';

  @override
  String get comingSoonFeature3Title => 'Neste dia';

  @override
  String get comingSoonFeature3Desc =>
      'Redescubra memórias salvas na mesma data em anos anteriores, trazendo fotos antigas e momentos significativos de volta à superfície.';

  @override
  String get comingSoonFeature4Title => 'Nossa história';

  @override
  String get comingSoonFeature4Desc =>
      'Uma página de história pessoal com a data em que você conheceu seu gato, marcos significativos, fotos selecionadas e memórias especiais.';

  @override
  String get comingSoonFeature5Title => 'Lembretes de memórias';

  @override
  String get comingSoonFeature5Desc =>
      'Lembretes locais opcionais, preferências de aviso e notificações controladas para revisitar memórias significativas.';

  @override
  String get comingSoonFeature6Title => 'Melhorias no arquivo';

  @override
  String get comingSoonFeature6Desc =>
      'Busca de memórias aprimorada, filtros por data e gato, favoritos e navegação mais rápida pelo arquivo.';

  @override
  String get comingSoonFeature7Title => 'Designs compartilháveis';

  @override
  String get comingSoonFeature7Desc =>
      'Mais layouts de colagem, temas visuais adicionais e formatos de exportação estilo story para compartilhar memórias selecionadas.';

  @override
  String get comingSoonFeature8Title => 'Ferramentas de arquivo pessoal';

  @override
  String get comingSoonFeature8Desc =>
      'Opções locais de exportação e restauração do arquivo, melhoria na integridade de arquivos, gerenciamento de armazenamento e proteção contra perda de dados.';

  @override
  String get legalConsentPrivacyCheckbox =>
      'Li e concordo com a Política de Privacidade.';

  @override
  String get legalConsentExitApp => 'Sair do app';

  @override
  String legalConsentVersionBadge(String version, String date) {
    return 'Versão legal $version · Vigência: $date';
  }

  @override
  String get legalConsentGateDescription =>
      'Atualizamos nossa Política de Privacidade e nossos Termos de Serviço. Leia e aceite os documentos atualizados para continuar usando o Meowoirs.';

  @override
  String get legalConsentGateTitle =>
      'Política de Privacidade e Termos atualizados';

  @override
  String get legalConsentReadDocumentHint => 'Toque para ler';

  @override
  String get legalConsentDeclinedNotice =>
      'É necessário aceitar ambos os documentos para utilizar o Meowoirs.';

  @override
  String get legalConsentReviewSectionTitle => 'Revisar documentos atualizados';

  @override
  String get legalConsentAcceptContinue => 'Aceitar e continuar';

  @override
  String get legalConsentTermsCheckbox =>
      'Li e concordo com os Termos de Serviço.';

  @override
  String get legalTitleKvkkNotice => 'Aviso de Privacidade KVKK (Turco)';

  @override
  String get legalTitleGdprNotice =>
      'Aviso de Privacidade RGPD (UE / EEE / RU)';

  @override
  String legalConsentVersionBadgePending(String version, String status) {
    return 'Versão legal $version · Data de vigência: $status';
  }

  @override
  String get premiumActiveReturnCta => 'Voltar ao Meowoirs';

  @override
  String get premiumActiveSubtitle =>
      'Obrigado por apoiar o Meowoirs. Seus benefícios Premium estão desbloqueados neste dispositivo.';

  @override
  String get premiumActiveTitle => 'Meowoirs Premium está ativo';

  @override
  String get premiumBadge => 'MEOWOIRS PREMIUM';

  @override
  String get premiumBenefitAdFreeDesc =>
      'Aproveite o Meowoirs sem banners nem anúncios intersticiais enquanto sua assinatura estiver ativa.';

  @override
  String get premiumBenefitAdFreeTitle => 'Experiência sem anúncios';

  @override
  String get premiumBenefitCollageDesc =>
      'Tenha acesso imediato quando o próximo recurso de Colagem de memórias for lançado no Meowoirs.';

  @override
  String get premiumBenefitCollageTitle => 'Colagem de memórias (Em breve)';

  @override
  String get premiumBenefitImmediateDesc =>
      'Desbloqueie recursos Premium atuais e futuros assim que estiverem disponíveis.';

  @override
  String get premiumBenefitImmediateTitle => 'Acesso imediato ao Premium';

  @override
  String get premiumBenefitsTitle => 'O que o Premium desbloqueia';

  @override
  String get premiumBillingMonthly => 'Cobrança mensal';

  @override
  String get premiumBillingSixMonths => 'Cobrança a cada 6 meses';

  @override
  String get premiumBillingThreeMonths => 'Cobrança a cada 3 meses';

  @override
  String get premiumChoosePlanTitle => 'Escolha seu plano';

  @override
  String premiumCtaStartTrial(int days) {
    return 'Iniciar $days dias grátis';
  }

  @override
  String premiumCtaSubscribe(String price) {
    return 'Continuar • $price';
  }

  @override
  String get premiumCtaSubscribeFallback => 'Assinar';

  @override
  String get premiumEntrySubtitle => 'Sem anúncios e futuros recursos Premium';

  @override
  String get premiumHeroPill => 'Cada gato merece um refúgio tranquilo';

  @override
  String get premiumHeroSubtitle =>
      'Apoie o Meowoirs para ter um diário sem anúncios e acesso imediato aos recursos Premium.';

  @override
  String get premiumHeroTitle => 'Guarde suas histórias sem interrupções';

  @override
  String get premiumManageSubscription => 'Gerenciar assinatura';

  @override
  String get premiumOfferingsLoading =>
      'Carregando planos de assinatura da loja...';

  @override
  String get premiumOfferingsUnavailable =>
      'Os planos de assinatura da loja estão indisponíveis neste dispositivo no momento.';

  @override
  String get premiumPlanMonthly => 'Mensal';

  @override
  String get premiumPlanSixMonths => '6 meses';

  @override
  String get premiumPlanThreeMonths => '3 meses';

  @override
  String get premiumPurchaseAlreadyOwned =>
      'Você já possui uma assinatura ativa. Seu status foi atualizado.';

  @override
  String get premiumPurchaseCancelled =>
      'Compra cancelada. Nenhuma cobrança foi realizada.';

  @override
  String get premiumPurchaseFailed =>
      'Não foi possível concluir a compra no momento. Tente novamente.';

  @override
  String get premiumPurchaseInProgress =>
      'Já existe outra compra ou restauração em andamento.';

  @override
  String get premiumPurchaseNetworkError =>
      'Erro de rede ao conectar com a loja. Verifique sua conexão e tente novamente.';

  @override
  String get premiumPurchasePending =>
      'Sua compra aguarda confirmação da loja. O Premium será ativado automaticamente após a conclusão.';

  @override
  String get premiumPurchaseSuccess =>
      'Bem-vindo ao Meowoirs Premium! Sua assinatura está ativa.';

  @override
  String get premiumRenewalNotice =>
      'As assinaturas são renovadas automaticamente, a menos que sejam canceladas antes da renovação nas configurações da sua conta da loja, conforme as regras da loja.';

  @override
  String get premiumRestoreEmpty =>
      'Nenhuma assinatura Premium ativa foi encontrada para esta conta da loja.';

  @override
  String get premiumRestoreFailed =>
      'Não foi possível restaurar as compras no momento. Tente novamente.';

  @override
  String get premiumRestorePurchases => 'Restaurar compras';

  @override
  String get premiumRestoreSuccess =>
      'Sua assinatura Meowoirs Premium foi restaurada.';

  @override
  String get premiumTransparencyNotice =>
      'Seus gatos, memórias, notas e fotos permanecem sempre armazenados localmente no dispositivo. Encerrar a assinatura nunca apaga seus dados.';

  @override
  String premiumTrialBadge(int days) {
    return '$days dias grátis';
  }

  @override
  String premiumTrialBillingDetail(int days, String price) {
    return 'Inclui $days dias de teste grátis para contas elegíveis; depois $price por período salvo cancelamento prévio.';
  }

  @override
  String get premiumActiveThanks =>
      'Obrigado por nos apoiar com o Meowoirs Support Pack! ❤️';

  @override
  String get premiumActiveDescription =>
      'Obrigado por nos ajudar a guardar as histórias dos seus gatos. Seus benefícios Premium já estão com você.';

  @override
  String get premiumActiveBenefitsTitle => 'Seus benefícios Premium';

  @override
  String get premiumActiveBenefitAdFree => 'Experiência sem anúncios';

  @override
  String get premiumActiveBenefitInstantAccess =>
      'Acesso imediato aos recursos Premium';

  @override
  String get premiumActiveBenefitNewFeatures =>
      'Acesso a novos recursos Premium assim que forem lançados';

  @override
  String get premiumMembershipTitle => 'Detalhes da assinatura';

  @override
  String get premiumDetailPlan => 'Plano de assinatura';

  @override
  String get premiumDetailStatus => 'Status da assinatura';

  @override
  String get premiumDetailNextRenewal => 'Próxima renovação';

  @override
  String get premiumDetailAccessUntil => 'Acesso até';

  @override
  String get premiumDetailRenewalPrice => 'Preço da renovação';

  @override
  String get premiumStatusActiveRenewing => 'Ativa · Renovação automática';

  @override
  String get premiumStatusTrial => 'Teste grátis · Renovação automática';

  @override
  String get premiumStatusCancelled =>
      'Cancelada · Ativa até a data de término';

  @override
  String get premiumStatusNonRenewing =>
      'Ativa · Não será renovada automaticamente';

  @override
  String get premiumStatusBillingIssue =>
      'Problema no pagamento · Verifique sua forma de pagamento';

  @override
  String get premiumDetailsPartial =>
      'Alguns detalhes da assinatura não estão disponíveis na loja agora. Toque em Gerenciar assinatura para ver as informações atuais.';

  @override
  String get premiumAutoRenewNoticeGooglePlay =>
      'Sua assinatura é renovada automaticamente a cada período de cobrança, a menos que seja cancelada. O pagamento é cobrado na sua conta do Google Play. Você pode gerenciar ou cancelar sua assinatura a qualquer momento nas configurações do Google Play.';

  @override
  String premiumTrialDisclosure(int days, String price, String period) {
    return 'Teste grátis de $days dias: você não será cobrado durante o teste. O primeiro pagamento ($price) é cobrado na sua conta da loja quando o teste termina. Depois, a assinatura é renovada $period por $price, a menos que seja cancelada.';
  }

  @override
  String get premiumRenewalPeriodMonthly => 'todo mês';

  @override
  String get premiumRenewalPeriodThreeMonths => 'a cada 3 meses';

  @override
  String get premiumRenewalPeriodSixMonths => 'a cada 6 meses';

  @override
  String get diagnosticsConsentCheckbox =>
      'Permito o envio opcional de relatórios técnicos de erros e falhas para ajudar a melhorar a estabilidade do aplicativo. Esta preferência é opcional e pode ser alterada a qualquer momento.';

  @override
  String get settingsDiagnosticsSectionTitle =>
      'Diagnóstico e Relatórios de Falhas';

  @override
  String get settingsDiagnosticsToggleTitle =>
      'Relatórios Técnicos Opcionais de Erros e Falhas';

  @override
  String get settingsDiagnosticsToggleDescription =>
      'Envia apenas relatórios técnicos de falhas e erros para melhorar a estabilidade do aplicativo; seus gatos, memórias e fotos nunca são compartilhados. Você pode desativar isso a qualquer momento.';

  @override
  String get collageTitle => 'Colagem';

  @override
  String get collageCreate => 'Criar colagem';

  @override
  String get collageMyCollages => 'Minhas colagens';

  @override
  String get collageChooseTemplate => 'Escolher modelo';

  @override
  String get collageChoosePhotos => 'Escolher fotos';

  @override
  String get collageSelectFromMemories => 'Selecionar das memórias';

  @override
  String get collageSelectedPhotos => 'Fotos selecionadas';

  @override
  String get collageReplacePhoto => 'Substituir foto';

  @override
  String get collageRemovePhoto => 'Remover foto';

  @override
  String get collageReorderPhotos => 'Reordenar fotos';

  @override
  String get collagePreview => 'Pré-visualização';

  @override
  String get collageSave => 'Salvar colagem';

  @override
  String get collageExportPng => 'Exportar PNG';

  @override
  String get collageShare => 'Compartilhar colagem';

  @override
  String get collageSaveToGallery => 'Salvar na galeria';

  @override
  String get collageDelete => 'Excluir colagem';

  @override
  String get collageEmptyArchive => 'Arquivo vazio';

  @override
  String get collagePremiumEarlyAccess => 'Acesso antecipado Premium';

  @override
  String get collageComingSoon => 'Em breve';

  @override
  String get collagePermissionDenied => 'Permissão negada';

  @override
  String get collageExportFailed => 'Falha ao exportar';

  @override
  String get collageSharingFailed => 'Falha ao compartilhar';

  @override
  String get collageGallerySaveFailed => 'Falha ao salvar na galeria';

  @override
  String get collageRetry => 'Tentar novamente';

  @override
  String get collageUnsavedChanges => 'Alterações não salvas';

  @override
  String get collageDiscardChanges => 'Descartar alterações';

  @override
  String get collageEmptyArchiveSubtitle =>
      'Suas colagens de memórias salvas aparecerão aqui.';

  @override
  String get collageDeleteConfirmTitle => 'Excluir colagem?';

  @override
  String get collageDeleteConfirmMessage =>
      'Isso remove a colagem salva do Meowoirs. Suas fotos originais da galeria e memórias não serão excluídas.';

  @override
  String get collageUnsavedChangesMessage =>
      'Você tem alterações não salvas na colagem. Descartar e sair?';

  @override
  String get collageKeepEditing => 'Continuar editando';

  @override
  String get collageSavedSuccess => 'Colagem salva';

  @override
  String get collageExportSuccess => 'PNG exportado';

  @override
  String get collageGallerySaveSuccess => 'Salvo na galeria';

  @override
  String get collageShareSuccess => 'Pronto para compartilhar';

  @override
  String get collageComingSoonDescription =>
      'A Colagem de Memórias chegará em breve. Suas memórias e fotos permanecem seguras no dispositivo.';

  @override
  String get collageEarlyAccessDescription =>
      'Desbloqueie a Colagem de Memórias agora com o Meowoirs Premium ou aguarde o acesso gratuito.';

  @override
  String collageFreeUnlockInDays(int days) {
    return 'Grátis para todos em $days dias';
  }

  @override
  String collageFreeUnlockInHours(int hours) {
    return 'Grátis para todos em $hours horas';
  }

  @override
  String get collageUnlockWithPremium => 'Desbloquear com Premium';

  @override
  String get collageEntitlementLoading => 'Verificando status da assinatura...';

  @override
  String get collageEntitlementError =>
      'Não foi possível verificar a assinatura agora. Suas colagens salvas permanecem seguras.';

  @override
  String get collageReadOnlyArchiveNotice =>
      'O acesso antecipado está bloqueado no momento. Você ainda pode visualizar, compartilhar e salvar suas colagens existentes.';

  @override
  String collagePhotoCountStatus(int count, int max) {
    return '$count / $max fotos';
  }

  @override
  String collagePhotoCountRequirement(int min, int max) {
    return 'Selecione entre $min e $max fotos para este modelo.';
  }

  @override
  String collageTemplateOverflowNotice(int count) {
    return '$count foto(s) selecionada(s) não cabem neste modelo e continuam mantidas na sua seleção.';
  }

  @override
  String get collageFromDeviceGallery => 'Galeria do dispositivo';

  @override
  String get collageNoMemoryPhotos =>
      'Nenhuma foto de memória disponível ainda.';

  @override
  String get collageBrokenPhotoNotice =>
      'Alguns arquivos de foto não estão mais disponíveis neste dispositivo.';

  @override
  String get collageSlotTapHint =>
      'Toque em um espaço de foto para substituí-la ou removê-la.';

  @override
  String get collageMoveLeft => 'Mover antes';

  @override
  String get collageMoveRight => 'Mover depois';

  @override
  String get collageOpen => 'Abrir';

  @override
  String get collageEdit => 'Editar';

  @override
  String get collageConfirm => 'Confirmar';

  @override
  String get collageCancel => 'Cancelar';

  @override
  String get collageTemplateClassicGrid => 'Grade clássica';

  @override
  String get collageTemplateTwoPhoto => '2 fotos';

  @override
  String get collageTemplateThreePhoto => '3 fotos';

  @override
  String get collageTemplateFourPhotoGrid => 'Grade de 4 fotos';

  @override
  String get collageTemplateFivePhoto => '5 fotos';

  @override
  String get collageTemplateSixPhoto => '6 fotos';

  @override
  String get collageTemplateVerticalStory => 'Story vertical';

  @override
  String get collageTemplatePolaroid => 'Instant Frame';

  @override
  String get collageTemplateMemoryBoard => 'Mural de memórias';

  @override
  String get profileCollageTitle => 'Memory Collage';

  @override
  String get profileCollageSubtitle =>
      'Crie colagens personalizadas com suas fotos.';

  @override
  String get profileCollageLaunchPending =>
      'O período de acesso antecipado de 90 dias começará na data de lançamento.';

  @override
  String profileCollageCountdown(int days, int hours, int minutes) {
    return 'Grátis para todos em ${days}d ${hours}h ${minutes}m';
  }

  @override
  String get collageUnlocksInTitle => 'COLLAGE DESBLOQUEIA EM';

  @override
  String get collageCountdownDaysLabel => 'DIAS';

  @override
  String get collageCountdownHoursLabel => 'HORAS';

  @override
  String get collageCountdownMinutesLabel => 'MIN';

  @override
  String get collageCountdownInactiveNotice =>
      'A contagem regressiva pública ainda não começou. Ela iniciará no lançamento oficial ou você pode desbloquear agora com Premium.';

  @override
  String collageLocalUnlockDateLabel(String dateTime) {
    return 'Desbloqueia no seu horário local: $dateTime';
  }

  @override
  String get collagePreviewExamplesTitle => 'Exemplos de pré-visualização';

  @override
  String get collagePreviewExamplesSubtitle =>
      'Explore todos os 9 modelos com layouts de exemplo antes de criar o seu.';

  @override
  String get collagePreviewModeBadge => 'Modo de prévia';

  @override
  String get collageAccessUnlockedTitle => 'Acesso ao Collage desbloqueado';

  @override
  String get collageFreeAccessInfo =>
      'Memory Collage agora é grátis para todos. Imagens exportadas de contas gratuitas incluem a marca MEOWOIRS.';

  @override
  String get collageBrandingSettingTitle => 'Marca na colagem';

  @override
  String get collageBrandingShow => 'Mostrar marca';

  @override
  String get collageBrandingHide => 'Ocultar marca';

  @override
  String get collageBrandingPremiumDesc =>
      'Escolha se as colagens exportadas incluem o logotipo e o nome MEOWOIRS em um canto aleatório.';

  @override
  String get collageBrandingFreeLockedDesc =>
      'Colagens exportadas de contas gratuitas sempre incluem a marca MEOWOIRS. Faça upgrade para Premium para ocultá-la.';

  @override
  String get settingsCollageSectionTitle => 'Colagem';

  @override
  String get collageUiCanvas => 'Tela';

  @override
  String get collageUiLayout => 'Layout';

  @override
  String get collageUiPhotos => 'Fotos';

  @override
  String get collageUiText => 'Texto';

  @override
  String get collageUiStickers => 'Adesivos';

  @override
  String get collageUiBorder => 'Borda';

  @override
  String get collageUiPreview => 'Pré-visualização';

  @override
  String get collageUiUndo => 'Desfazer';

  @override
  String get collageUiRedo => 'Refazer';

  @override
  String get collageUiSave => 'Salvar';

  @override
  String get collageUiExport => 'Exportar';

  @override
  String get collageUiDuplicate => 'Duplicar';

  @override
  String get collageUiFront => 'Frente';

  @override
  String get collageUiForward => 'Avançar';

  @override
  String get collageUiBackward => 'Recuar';

  @override
  String get collageUiBack => 'Voltar';

  @override
  String get collageUiDelete => 'Excluir';

  @override
  String get collageUiBlendMode => 'Modo de mesclagem';

  @override
  String get collageUiAddPhotos => 'Adicionar fotos';

  @override
  String get collageUiMemories => 'Memórias';

  @override
  String get collageUiReplace => 'Substituir';

  @override
  String get collageUiSwap => 'Trocar';

  @override
  String get collageUiRemove => 'Remover';

  @override
  String get collageUiCover => 'Cobrir';

  @override
  String get collageUiContain => 'Conter';

  @override
  String get collageUiFill => 'Preencher';

  @override
  String get collageUiZoom => 'Zoom';

  @override
  String get collageUiRotate => 'Girar';

  @override
  String get collageUiCropTop => 'Cortar topo';

  @override
  String get collageUiCropBottom => 'Cortar base';

  @override
  String get collageUiCropLeft => 'Cortar esquerda';

  @override
  String get collageUiCropRight => 'Cortar direita';

  @override
  String get collageUiBrightness => 'Brilho';

  @override
  String get collageUiContrast => 'Contraste';

  @override
  String get collageUiSaturation => 'Saturação';

  @override
  String get collageUiWarmth => 'Calor';

  @override
  String get collageUiVignette => 'Vinheta';

  @override
  String get collageUiAngle => 'Ângulo';

  @override
  String get collageUiAddText => 'Adicionar texto';

  @override
  String get collageUiFont => 'Fonte';

  @override
  String get collageUiSize => 'Tamanho';

  @override
  String get collageUiBold => 'Negrito';

  @override
  String get collageUiItalic => 'Itálico';

  @override
  String get collageUiAlignLeft => 'Esquerda';

  @override
  String get collageUiAlignCenter => 'Centralizar';

  @override
  String get collageUiAlignRight => 'Direita';

  @override
  String get collageUiShadow => 'Sombra';

  @override
  String get collageUiOutline => 'Contorno';

  @override
  String get collageUiOutlineColor => 'Cor do contorno';

  @override
  String get collageUiSolid => 'Cor sólida';

  @override
  String get collageUiGradient => 'Gradiente';

  @override
  String get collageUiPattern => 'Padrão';

  @override
  String get collageUiImage => 'Imagem';

  @override
  String get collageUiChooseBackgroundPhoto => 'Escolher foto de fundo';

  @override
  String get collageUiClearImage => 'Remover imagem';

  @override
  String get collageUiCanvasMargin => 'Margem da tela';

  @override
  String get collageUiPhotoSpacing => 'Espaçamento das fotos';

  @override
  String get collageUiPhotoBorder => 'Borda da foto';

  @override
  String get collageUiPhotoBorderColor => 'Cor da borda';

  @override
  String get collageUiCornerRadius => 'Raio dos cantos';

  @override
  String get collageUiEmojiStickers => 'Adesivos de emoji';

  @override
  String get collageUiShapes => 'Formas';

  @override
  String get collageUiShapeColor => 'Cor da forma';

  @override
  String get collageUiOverlayBlendMode => 'Modo de mesclagem';

  @override
  String get collageUiLayerOrder => 'Ordem das camadas e ações';

  @override
  String get collageUiTextCardColors => 'Cores de texto e cartão';

  @override
  String get collageUiTextContentLabel =>
      'Texto multilíngue (Unicode compatível)';

  @override
  String get collageUiBackground => 'Fundo';

  @override
  String get collageStudioTitle => 'Estúdio de Colagem';

  @override
  String get collageStudioHeroTitle => 'Suas memórias, lindamente organizadas';

  @override
  String get collageStudioHeroSubtitle =>
      'Explore estilos editoriais curados e torne-os seus.';

  @override
  String get collageStudioCreate => 'Criar colagem';

  @override
  String get collageStudioExplore => 'Explorar estilos';

  @override
  String get collageStudioFeaturedTitle => 'Estilos em destaque';

  @override
  String get collageStudioToolsTitle => 'Ferramentas do estúdio';

  @override
  String get collageStudioCatAll => 'Todos';

  @override
  String get collageStudioCatEditorial => 'Editorial';

  @override
  String get collageStudioCatLuxury => 'Luxo';

  @override
  String get collageStudioCatStory => 'História';

  @override
  String get collageStudioCatFilm => 'Filme';

  @override
  String get collageStudioCatMinimal => 'Minimalista';

  @override
  String get collageStudioCatTravel => 'Viagens';

  @override
  String get collageStudioEditDesign => 'Editar este design';

  @override
  String get collageStudioDetailLayout => 'Layout';

  @override
  String get collageStudioDetailStyle => 'Estilo';

  @override
  String get collageStudioDetailAbout => 'Sobre';

  @override
  String get collageStudioDetailTechniques => 'Técnicas';

  @override
  String get collageStudioSampleNote =>
      'As pré-visualizações usam fotos de exemplo incluídas — as suas fotos permanecem privadas.';

  @override
  String get collageStudioGroupPhoto => 'Foto';

  @override
  String get collageStudioGroupText => 'Texto';

  @override
  String get collageStudioGroupLayers => 'Camadas';

  @override
  String get collageStudioGroupBackground => 'Fundo';

  @override
  String get collageStudioGroupCreative => 'Criativo';

  @override
  String get collageStudioGroupExport => 'Exportar';

  @override
  String get collageCountdownSecondsLabel => 'SEGUNDOS';

  @override
  String get collageGalleryCountdownTitle => 'A grande revelação';

  @override
  String get collageGalleryFreeDesignBadge => 'GRÁTIS';

  @override
  String get collageGalleryPremiumDesignBadge => 'PREMIUM';

  @override
  String get collageGalleryAccessHint =>
      '10 designs são grátis para editar para sempre. O Premium desbloqueia a coleção completa.';

  @override
  String get premiumUnlockDialogTitle => 'Desbloqueie sua criatividade';

  @override
  String get premiumUnlockDialogDescription =>
      'Desbloqueie todos os designs de colagem e desfrute da experiência criativa completa da MEOWOIRS.';

  @override
  String get premiumUnlockFeatureTemplates =>
      'Todos os modelos de colagem premium.';

  @override
  String get premiumUnlockFeatureLayouts => 'Layouts criativos exclusivos.';

  @override
  String get premiumUnlockFeatureAdFree => 'Experiência sem anúncios.';

  @override
  String get premiumUnlockFeatureEarlyAccess =>
      'Acesso instantâneo a novos recursos.';

  @override
  String get premiumUnlockFeatureBranding => 'Controles de marca premium.';

  @override
  String get premiumUnlockExploreButton => 'Explorar Premium';

  @override
  String get premiumUnlockLaterButton => 'Talvez depois';

  @override
  String get premiumUnlockCountdownCaption =>
      'Ou espere — todos os designs desbloqueiam gratuitamente em:';

  @override
  String get premiumStorekitPreviewBadge =>
      'Pré-visualização do StoreKit — os preços são valores de teste do simulador; as compras estão desativadas nesta versão de pré-visualização.';

  @override
  String get premiumStorekitPreviewNotice =>
      'Versão de pré-visualização: as compras estão desativadas. Assinar funciona na versão da App Store.';
}
