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
  String routeDistanceKm(String km) {
    return '$km km';
  }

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
    return '−$km km';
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
  String get optimizedStartSoon =>
      'Iniciar a rota (entregar, comprovante) chega na etapa 4.';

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
}
