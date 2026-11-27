// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Rotas';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonRemove => 'Remover';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String packagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes',
      one: '1 pacote',
    );
    return '$_temp0';
  }

  @override
  String stopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas',
      one: '1 parada',
      zero: 'Nenhuma parada',
    );
    return '$_temp0';
  }

  @override
  String stopLocating(String address) {
    return 'Localizando $address…';
  }

  @override
  String get stopReviewHint => 'Posição aproximada · conferir';

  @override
  String get devComponentsTitle => 'Componentes';

  @override
  String get routesTitle => 'Rotas';

  @override
  String get routesNew => 'Nova rota';

  @override
  String get routesCreateFirst => 'Criar primeira rota';

  @override
  String get routesEmptyTitle => 'Nenhuma rota por aqui.';

  @override
  String get routesEmptyBody => 'A primeira sai em menos de um minuto.';

  @override
  String get routesEmptyStep1Title => 'Adicione os endereços';

  @override
  String get routesEmptyStep1Body => 'Digite ou cole a lista do WhatsApp';

  @override
  String get routesEmptyStep2Title => 'Confira os duvidosos';

  @override
  String get routesEmptyStep2Body => 'Só os que o app não achou com certeza';

  @override
  String get routesEmptyStep3Title => 'Otimize e saia';

  @override
  String get routesEmptyStep3Body => 'A ordem e os horários ficam prontos';

  @override
  String get routesSectionAll => 'Suas rotas';

  @override
  String get routeNotOptimized => 'ainda não otimizada';

  @override
  String routeDefaultName(String date) {
    return 'Rota de $date';
  }

  @override
  String get routeStatusDraft => 'Rascunho';

  @override
  String get routeStatusOptimizing => 'Otimizando';

  @override
  String get routeStatusOptimized => 'Otimizada';

  @override
  String get routeStatusInProgress => 'Em andamento';

  @override
  String get routeStatusDone => 'Concluída';

  @override
  String get routeActionRename => 'Renomear';

  @override
  String get routeActionDuplicate => 'Duplicar';

  @override
  String get routeActionDelete => 'Excluir';

  @override
  String routeDeleteConfirmTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get routeDeleteConfirmBody =>
      'A rota e as paradas somem do aparelho e do servidor.';

  @override
  String get routeRenameTitle => 'Nome da rota';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonMoreActions => 'Mais ações';

  @override
  String get errorNetwork =>
      'Sem conexão com o servidor. Confira a internet e tente de novo.';

  @override
  String get errorGeneric => 'Algo deu errado. Tente de novo.';

  @override
  String get routeAddAddressLabel => 'Adicionar endereço';

  @override
  String get routeAddAddressHint => 'Rua, número e bairro';

  @override
  String get routePasteList => 'Colar lista';

  @override
  String get routeRename => 'Renomear rota';

  @override
  String get routeStopsHeader => 'Paradas';

  @override
  String routeReviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count endereços para conferir.',
      one: '1 endereço para conferir.',
    );
    return '$_temp0';
  }

  @override
  String get routeReviewBody => 'O pino pode estar fora da porta.';

  @override
  String routeContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar com $count paradas',
      one: 'Continuar com 1 parada',
      zero: 'Adicione paradas',
    );
    return '$_temp0';
  }

  @override
  String get routeEmptyStops =>
      'Nenhuma parada ainda. Digite um endereço acima ou cole a lista.';

  @override
  String get stopNotFound => 'Não encontrado · conferir';

  @override
  String get pasteTitle => 'Colar lista';

  @override
  String get pasteClear => 'Limpar';

  @override
  String get pasteHelp =>
      'Um endereço por linha. Pode colar do WhatsApp do jeito que veio.';

  @override
  String get pasteFieldLabel => 'Lista de endereços';

  @override
  String get pasteHint => 'Cole aqui os endereços, um por linha';

  @override
  String pasteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas',
      one: '1 linha',
      zero: 'Nenhuma linha',
    );
    return '$_temp0';
  }

  @override
  String pasteAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count endereços',
      one: 'Adicionar 1 endereço',
      zero: 'Adicionar',
    );
    return '$_temp0';
  }

  @override
  String pasteResult(String lines, String stops) {
    return '$lines viraram $stops.';
  }

  @override
  String pasteResultGrouped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count endereços repetidos foram juntados.',
      one: '1 endereço repetido foi juntado.',
    );
    return '$_temp0';
  }

  @override
  String get stopEditTitle => 'Editar parada';

  @override
  String get stopFieldAddress => 'Endereço';

  @override
  String get stopFieldComplements => 'Complementos (separe por vírgula)';

  @override
  String get stopFieldNotes => 'Observação';

  @override
  String get stopFieldPackages => 'Pacotes';

  @override
  String get stopFieldWindow => 'Janela de horário';

  @override
  String get stopWindowFrom => 'De';

  @override
  String get stopWindowTo => 'Até';

  @override
  String get stopWindowNone => 'Sem janela';

  @override
  String get stopFieldPriority => 'Prioridade alta';

  @override
  String get stopPriorityHint =>
      'Tenta encaixar esta parada mais cedo na rota.';

  @override
  String stopUngroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Separar em $count paradas',
    );
    return '$_temp0';
  }

  @override
  String get stopDelete => 'Excluir parada';

  @override
  String get commonLess => 'Menos';

  @override
  String get commonMore => 'Mais';

  @override
  String get errorRouteTooLarge => 'Máximo de 250 paradas por rota.';

  @override
  String get errorInvalidState => 'Esta rota não pode ser editada agora.';

  @override
  String get errorBudget => 'Não deu para localizar agora. Tente mais tarde.';

  @override
  String get errorValidation => 'Confira os dados e tente de novo.';

  @override
  String get routeReviewAction => 'Revisar';

  @override
  String get reviewTitle => 'Conferindo';

  @override
  String get reviewClose => 'Fechar revisão';

  @override
  String get reviewDragHint => 'Arraste o mapa até a porta';

  @override
  String get reviewTagApprox => 'Posição aproximada';

  @override
  String get reviewTagNotFound => 'Não encontrado';

  @override
  String get reviewWhyStreet =>
      'Achamos a rua, mas não o número. Coloque o pino na porta certa e ele fica salvo para as próximas vezes.';

  @override
  String get reviewWhyAmbiguous =>
      'Tem rua com este nome em mais de um bairro. Confira se é este o lugar.';

  @override
  String get reviewWhyNeighbor =>
      'Usamos um número vizinho. Confira se o pino está na porta.';

  @override
  String get reviewWhyApprox =>
      'A posição pode estar fora da porta. Coloque o pino no lugar certo e ele fica salvo para as próximas vezes.';

  @override
  String get reviewWhyNotFound =>
      'Não achamos este endereço. Arraste o mapa até a porta, ou corrija o endereço.';

  @override
  String get reviewConfirm => 'Está certo';

  @override
  String get reviewUseHere => 'Usar esta posição';

  @override
  String get reviewEditAddress => 'Editar endereço';

  @override
  String get reviewRemove => 'Remover parada';

  @override
  String get reviewDone => 'Tudo conferido.';

  @override
  String get configTitle => 'Antes de sair';

  @override
  String get configStart => 'PARTIDA';

  @override
  String get configStartNone => 'Escolher partida';

  @override
  String get configStartPrompt => 'Endereço de onde você sai';

  @override
  String get configEnd => 'CHEGADA';

  @override
  String get configEndNone => 'Sem chegada';

  @override
  String get configEndReturn => 'Voltar ao início';

  @override
  String get configEndOther => 'Outro lugar';

  @override
  String get configEndPrompt => 'Endereço de chegada';

  @override
  String get configDeparture => 'Saída';

  @override
  String get configDepartureHint => 'Os horários previstos partem daqui';

  @override
  String get configNow => 'Agora';

  @override
  String get configStops => 'paradas';

  @override
  String get configPackages => 'pacotes';

  @override
  String get configWindows => 'com horário';

  @override
  String get configOptimize => 'Otimizar rota';

  @override
  String get configNeedStart => 'Escolha a partida para otimizar.';

  @override
  String get configPlaceNotFound =>
      'Não achamos esse endereço. Confira e tente de novo.';

  @override
  String get optimizingOverline => 'OTIMIZANDO';

  @override
  String optimizingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Achando a melhor ordem para $count paradas.',
      one: 'Achando a melhor ordem para 1 parada.',
    );
    return '$_temp0';
  }

  @override
  String get optimizingStepAddresses => 'Endereços no mapa';

  @override
  String get optimizingStepTimes => 'Tempo entre cada parada';

  @override
  String get optimizingStepWindows => 'Encaixando janelas de horário…';

  @override
  String get optimizingHint =>
      'Leva poucos segundos. Pode deixar o app aberto.';

  @override
  String get optimizingCancel => 'Cancelar';

  @override
  String get optimizingDone => 'Pronto · ver a rota';

  @override
  String get optimizingFailed =>
      'Não deu para otimizar agora. Tente de novo em instantes.';

  @override
  String get optimizedTitle => 'Rota otimizada';

  @override
  String get optimizedDistance => 'distância';

  @override
  String get optimizedDuration => 'duração';

  @override
  String get optimizedEnd => 'término';

  @override
  String optimizedSaved(String km) {
    return '−$km';
  }

  @override
  String optimizedOutTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas ficaram de fora.',
      one: '1 parada ficou de fora.',
    );
    return '$_temp0';
  }

  @override
  String get optimizedOutBody => 'Veja o motivo e resolva.';

  @override
  String get optimizedOutAction => 'Ver';

  @override
  String get optimizedStale => 'A rota mudou depois de otimizar.';

  @override
  String get optimizedStaleBody =>
      'Reotimize para atualizar a ordem e os horários.';

  @override
  String get optimizedReoptimize => 'Reotimizar';

  @override
  String get optimizedReorder => 'Reordenar à mão';

  @override
  String get optimizedEditStops => 'Editar paradas';

  @override
  String get optimizedStart => 'Iniciar rota';

  @override
  String get optimizedFrom => 'Partida';

  @override
  String get optimizedBackToStart => 'Volta ao início';

  @override
  String get optimizedArrival => 'Chegada';

  @override
  String get outTitle => 'Fora da rota';

  @override
  String outIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas não couberam. Resolva e reotimize.',
      one: '1 parada não coube. Resolva e reotimize.',
    );
    return '$_temp0';
  }

  @override
  String outWindow(String window) {
    return 'Janela $window, mas a rota passa por ali fora desse horário.';
  }

  @override
  String get outNoPin =>
      'Ainda sem posição no mapa. Coloque o pino e ela entra na rota.';

  @override
  String get outUnreachable =>
      'Não achamos caminho de carro até aqui. Confira o pino.';

  @override
  String get outChangeTime => 'Mudar horário';

  @override
  String get outRemoveWindow => 'Tirar a janela';

  @override
  String get outRemove => 'Remover da rota';

  @override
  String get outPlacePin => 'Colocar o pino';

  @override
  String get outContinue => 'Seguir sem elas';

  @override
  String get reorderTitle => 'Reordenar';

  @override
  String get reorderHint =>
      'Arraste para mudar a ordem. Os horários são recalculados.';

  @override
  String get reorderSave => 'Salvar ordem';

  @override
  String get permTitle => 'Sua localização, só com o app aberto.';

  @override
  String get permBenefit1 => 'Partida da rota sem digitar nada';

  @override
  String get permBenefit2 => 'Você no mapa durante as entregas';

  @override
  String get permBenefit3 => 'Aviso quando chegar na parada';

  @override
  String get permPrivacy =>
      'Sua posição não sai do celular. Ninguém acompanha você.';

  @override
  String get permAllow => 'Permitir localização';

  @override
  String get permNotNow => 'Agora não';

  @override
  String get permDeniedForever =>
      'A localização está bloqueada para o Rotas. Libere nos ajustes do celular.';

  @override
  String get permServiceOff => 'A localização do celular está desligada.';

  @override
  String get permOpenSettings => 'Abrir ajustes';

  @override
  String get permNoFix =>
      'Não deu para pegar sua posição agora. Tente de novo ou digite o endereço.';

  @override
  String get configUseLocation => 'Usar minha localização';

  @override
  String get configTypeAddress => 'Digitar endereço';

  @override
  String get configMyLocation => 'Minha localização';

  @override
  String get configLocating => 'Pegando sua posição…';

  @override
  String get loginTitle => 'Sua rota do dia, na ordem certa.';

  @override
  String get loginBody => 'Cole a lista, otimize e saia entregando.';

  @override
  String get loginGoogle => 'Continuar com Google';

  @override
  String get loginApple => 'Continuar com Apple';

  @override
  String get loginEmail => 'Entrar com e-mail';

  @override
  String get loginTermsPrefix => 'Ao continuar, você aceita os ';

  @override
  String get loginTerms => 'Termos de uso';

  @override
  String get loginTermsAnd => ' e a ';

  @override
  String get loginPrivacy => 'Política de privacidade';

  @override
  String get languageName => 'Português';

  @override
  String get languageSystem => 'Idioma do celular';

  @override
  String get languagePick => 'Idioma';

  @override
  String get emailTitleSignIn => 'Entrar com e-mail';

  @override
  String get emailTitleSignUp => 'Criar conta';

  @override
  String get emailField => 'E-mail';

  @override
  String get passwordField => 'Senha';

  @override
  String get passwordHint => 'Mínimo de 6 caracteres';

  @override
  String get emailSignIn => 'Entrar';

  @override
  String get emailSignUp => 'Criar conta';

  @override
  String get emailToSignUp => 'Não tem conta? Criar conta';

  @override
  String get emailToSignIn => 'Já tem conta? Entrar';

  @override
  String get emailForgot => 'Esqueci a senha';

  @override
  String get emailResetSent =>
      'Se esse e-mail tiver conta, enviamos um link para criar uma senha nova.';

  @override
  String get authErrorInvalid => 'E-mail ou senha incorretos.';

  @override
  String get authErrorEmailInUse =>
      'Já existe uma conta com esse e-mail. Entre com ele.';

  @override
  String get authErrorWeak => 'Senha fraca: use pelo menos 6 caracteres.';

  @override
  String get authErrorEmail => 'Esse e-mail não parece válido.';

  @override
  String get authErrorTooMany =>
      'Muitas tentativas. Espere um pouco e tente de novo.';

  @override
  String get authErrorNetwork => 'Sem conexão. Confira a internet.';

  @override
  String get authErrorUnknown => 'Não deu para entrar agora. Tente de novo.';

  @override
  String get accountMenu => 'Conta';

  @override
  String get signOut => 'Sair';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsPlanFree => 'Grátis';

  @override
  String get settingsOnStreet => 'NA RUA';

  @override
  String get settingsNavApp => 'App de navegação';

  @override
  String get settingsServiceTime => 'Tempo em cada parada';

  @override
  String get settingsDistance => 'Distância';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get navAuto => 'Automático';

  @override
  String get navWaze => 'Waze';

  @override
  String get navGoogle => 'Google Maps';

  @override
  String get navApple => 'Apple Maps';

  @override
  String get unitsKm => 'Quilômetros';

  @override
  String get unitsMi => 'Milhas';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get serviceTimeHint =>
      'Vale para as paradas que você adicionar daqui pra frente.';

  @override
  String get settingsSubscription => 'ASSINATURA';

  @override
  String get settingsPlanFreeRow => 'Plano grátis';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsYourData => 'SEUS DADOS';

  @override
  String get settingsExport => 'Exportar meus dados';

  @override
  String get settingsExportFormat => 'JSON';

  @override
  String get settingsDelete => 'Excluir conta';

  @override
  String get deleteTitle => 'Excluir sua conta?';

  @override
  String get deleteBody =>
      'Suas rotas e paradas são apagadas na hora e a conta deixa de existir. Não dá para desfazer.';

  @override
  String get deleteConfirm => 'Excluir para sempre';

  @override
  String get deleteDone => 'Conta excluída.';

  @override
  String settingsVersion(String version) {
    return 'versão $version';
  }

  @override
  String get exportSubject => 'Meus dados do Rotas';

  @override
  String get suggestExact => 'número confirmado';

  @override
  String get suggestApprox => 'número aproximado';

  @override
  String get suggestStreet => 'escolha e digite o número';

  @override
  String runProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String runEndsAt(String time) {
    return 'fim $time';
  }

  @override
  String get runNextStop => 'Próxima parada';

  @override
  String get runEtaCaption => 'previsto';

  @override
  String get runNavigate => 'Navegar';

  @override
  String runNavigateIn(String app) {
    return 'no $app';
  }

  @override
  String get runNavigateFailed => 'Não foi possível abrir o app de navegação.';

  @override
  String get runDelivered => 'Entregue';

  @override
  String get runNotDelivered => 'Não entregue';

  @override
  String get runSkip => 'Pular';

  @override
  String get runSkipped => 'Pulada';

  @override
  String get runReoptimize => 'Reotimizar';

  @override
  String get runFinishDay => 'Encerrar dia';

  @override
  String runArrived(int meters) {
    return 'Chegou? Está a $meters m.';
  }

  @override
  String get runMarkDelivered => 'Marcar entregue';

  @override
  String runPendingSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações esperando sinal',
      one: '1 ação esperando sinal',
    );
    return '$_temp0';
  }

  @override
  String get runUndo => 'Desfazer';

  @override
  String runDoneDelivered(int n) {
    return 'Parada $n entregue';
  }

  @override
  String runDoneFailed(int n) {
    return 'Parada $n: não entregue';
  }

  @override
  String runDoneSkipped(int n) {
    return 'Parada $n pulada';
  }

  @override
  String get reasonAbsent => 'Ninguém atendeu';

  @override
  String get reasonNotFound => 'Endereço não encontrado';

  @override
  String get reasonRefused => 'Recusado';

  @override
  String get reasonOther => 'Outro motivo';

  @override
  String get runFinishTitle => 'Encerrar o dia?';

  @override
  String runFinishBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas ainda estão pendentes e ficam assim.',
      one: '1 parada ainda está pendente e fica assim.',
      zero: 'Todas as paradas foram feitas.',
    );
    return '$_temp0';
  }

  @override
  String get runFinishConfirm => 'Encerrar';

  @override
  String get runReoptimizing => 'Reotimizando o que falta…';

  @override
  String get runReoptimizeOffline =>
      'Para reotimizar é preciso sinal. Suas entregas estão guardadas.';

  @override
  String get runReoptimizeFailed =>
      'Não deu para reotimizar agora. Tente de novo.';

  @override
  String get runNoLocation => 'Não achamos sua posição. Confira o GPS.';

  @override
  String runCompleteBody(int delivered, int failed, int skipped) {
    return '$delivered entregues · $failed não entregues · $skipped puladas';
  }

  @override
  String get runBackToRoutes => 'Voltar às rotas';

  @override
  String get runNoNext => 'Não sobrou parada pendente na ordem.';

  @override
  String get runStops => 'Paradas';

  @override
  String get runNotSaved =>
      'Esta rota não está guardada no celular. Conecte-se à internet para abrir.';

  @override
  String homeRunning(String name) {
    return 'Em andamento: $name';
  }

  @override
  String get homeContinue => 'Continuar';

  @override
  String get proofTitle => 'Comprovante';

  @override
  String get proofClose => 'Fechar';

  @override
  String get proofTakePhoto => 'Tirar foto';

  @override
  String get proofPhotoHint => 'Opcional · porta, pacote ou quem recebeu';

  @override
  String get proofRetake => 'Trocar foto';

  @override
  String get proofRemovePhoto => 'Remover';

  @override
  String get proofAddPhoto => 'Adicionar foto';

  @override
  String get proofCameraFailed => 'Não foi possível abrir a câmera.';

  @override
  String get proofNote => 'Observação';

  @override
  String get proofNoteHint => 'Ex.: deixado com o porteiro Jorge';

  @override
  String get proofNoteOptional => 'Observação (opcional)';

  @override
  String get proofWhatHappened => 'O que aconteceu?';

  @override
  String proofConfirmNext(int n) {
    return 'Confirmar e ir para a $n';
  }

  @override
  String proofRegisterNext(int n) {
    return 'Registrar e ir para a $n';
  }

  @override
  String get proofConfirmLast => 'Confirmar e concluir';

  @override
  String get proofRegisterLast => 'Registrar e concluir';

  @override
  String get proofSavedOffline =>
      'Salvo no aparelho. Sobe quando o sinal voltar.';

  @override
  String get settingsProofOnDelivery => 'Comprovante na entrega';

  @override
  String get settingsProofOnDeliveryHint =>
      'Ao tocar em Entregue, abre foto e observação';

  @override
  String get summaryClosed => 'Dia fechado.';

  @override
  String summaryDeliveredOf(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'de $total paradas\nentregues',
      one: 'de 1 parada\nentregue',
    );
    return '$_temp0';
  }

  @override
  String get summaryDistance => 'Distância';

  @override
  String get summaryTime => 'Tempo na rua';

  @override
  String get summarySaved => 'a menos do que rodando na ordem da lista';

  @override
  String get summaryNotDelivered => 'Não entregues';

  @override
  String get summaryNotVisited => 'Não visitada';

  @override
  String get summaryDuplicate => 'Duplicar para amanhã';

  @override
  String get commonClose => 'Fechar';

  @override
  String get paywallStopsLabel => 'paradas por rota';

  @override
  String get paywallTitle => 'Rota do tamanho do seu dia.';

  @override
  String paywallReasonStops(int limit) {
    return 'O plano grátis vai até $limit paradas por rota.';
  }

  @override
  String get paywallReasonOptimizations =>
      'A otimização grátis de hoje já foi usada.';

  @override
  String paywallBenefitStops(int max) {
    return 'Até $max paradas por rota';
  }

  @override
  String get paywallBenefitStopsHint =>
      'Endereços repetidos contam como uma só.';

  @override
  String get paywallBenefitOptimize => 'Otimize quantas vezes precisar';

  @override
  String get paywallBenefitOptimizeHint =>
      'Cliente mudou o horário? Reotimiza no meio da rota.';

  @override
  String paywallBenefitTrial(int days) {
    return '$days dias grátis no seu dia real';
  }

  @override
  String get paywallBenefitTrialHint => 'Testa com a sua rota antes de pagar.';

  @override
  String get paywallPlanName => 'Pro mensal';

  @override
  String get paywallCancelAnytime => 'Cancele na loja quando quiser';

  @override
  String get paywallPerMonth => 'por mês, após o teste';

  @override
  String paywallStartTrial(int days) {
    return 'Começar $days dias grátis';
  }

  @override
  String get paywallPrivacy => 'Privacidade';

  @override
  String get paywallTerms => 'Termos';

  @override
  String get paywallWelcome => 'Pronto! Você é Pro.';

  @override
  String get paywallNothingToRestore =>
      'Nenhuma assinatura encontrada nesta conta.';

  @override
  String get paywallStoreError => 'A loja não respondeu. Tente de novo.';

  @override
  String get paywallFakeNote => 'Compra simulada (desenvolvimento)';

  @override
  String routeStopsOfLimit(int count, int limit) {
    return '$count de $limit paradas';
  }

  @override
  String get settingsPlanPro => 'Pro';

  @override
  String settingsPlanProUntil(String date) {
    return 'Pro até $date';
  }

  @override
  String settingsPlanTrialUntil(String date) {
    return 'Teste grátis até $date';
  }

  @override
  String get settingsSeePro => 'Ver o Pro';

  @override
  String get deleteBodyPro =>
      'Sua assinatura Pro continua na loja: cancele no Google Play para não ser cobrado.';

  @override
  String get errorPlanLimit => 'Seu plano não permite isso.';
}
