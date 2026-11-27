import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rotas'**
  String get appTitle;

  /// No description provided for @commonBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get commonBack;

  /// No description provided for @commonRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get commonRemove;

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get commonRetry;

  /// No description provided for @packagesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pacote} other{{count} pacotes}}'**
  String packagesCount(int count);

  /// No description provided for @stopsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma parada} =1{1 parada} other{{count} paradas}}'**
  String stopsCount(int count);

  /// No description provided for @stopLocating.
  ///
  /// In pt, this message translates to:
  /// **'Localizando {address}…'**
  String stopLocating(String address);

  /// No description provided for @stopReviewHint.
  ///
  /// In pt, this message translates to:
  /// **'Posição aproximada · conferir'**
  String get stopReviewHint;

  /// No description provided for @devComponentsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Componentes'**
  String get devComponentsTitle;

  /// No description provided for @routesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rotas'**
  String get routesTitle;

  /// No description provided for @routesNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova rota'**
  String get routesNew;

  /// No description provided for @routesCreateFirst.
  ///
  /// In pt, this message translates to:
  /// **'Criar primeira rota'**
  String get routesCreateFirst;

  /// No description provided for @routesEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rota por aqui.'**
  String get routesEmptyTitle;

  /// No description provided for @routesEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'A primeira sai em menos de um minuto.'**
  String get routesEmptyBody;

  /// No description provided for @routesEmptyStep1Title.
  ///
  /// In pt, this message translates to:
  /// **'Adicione os endereços'**
  String get routesEmptyStep1Title;

  /// No description provided for @routesEmptyStep1Body.
  ///
  /// In pt, this message translates to:
  /// **'Digite ou cole a lista do WhatsApp'**
  String get routesEmptyStep1Body;

  /// No description provided for @routesEmptyStep2Title.
  ///
  /// In pt, this message translates to:
  /// **'Confira os duvidosos'**
  String get routesEmptyStep2Title;

  /// No description provided for @routesEmptyStep2Body.
  ///
  /// In pt, this message translates to:
  /// **'Só os que o app não achou com certeza'**
  String get routesEmptyStep2Body;

  /// No description provided for @routesEmptyStep3Title.
  ///
  /// In pt, this message translates to:
  /// **'Otimize e saia'**
  String get routesEmptyStep3Title;

  /// No description provided for @routesEmptyStep3Body.
  ///
  /// In pt, this message translates to:
  /// **'A ordem e os horários ficam prontos'**
  String get routesEmptyStep3Body;

  /// No description provided for @routesSectionAll.
  ///
  /// In pt, this message translates to:
  /// **'Suas rotas'**
  String get routesSectionAll;

  /// No description provided for @routeNotOptimized.
  ///
  /// In pt, this message translates to:
  /// **'ainda não otimizada'**
  String get routeNotOptimized;

  /// No description provided for @routeDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Rota de {date}'**
  String routeDefaultName(String date);

  /// No description provided for @routeStatusDraft.
  ///
  /// In pt, this message translates to:
  /// **'Rascunho'**
  String get routeStatusDraft;

  /// No description provided for @routeStatusOptimizing.
  ///
  /// In pt, this message translates to:
  /// **'Otimizando'**
  String get routeStatusOptimizing;

  /// No description provided for @routeStatusOptimized.
  ///
  /// In pt, this message translates to:
  /// **'Otimizada'**
  String get routeStatusOptimized;

  /// No description provided for @routeStatusInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get routeStatusInProgress;

  /// No description provided for @routeStatusDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get routeStatusDone;

  /// No description provided for @routeActionRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get routeActionRename;

  /// No description provided for @routeActionDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar'**
  String get routeActionDuplicate;

  /// No description provided for @routeActionDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get routeActionDelete;

  /// No description provided for @routeDeleteConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir “{name}”?'**
  String routeDeleteConfirmTitle(String name);

  /// No description provided for @routeDeleteConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'A rota e as paradas somem do aparelho e do servidor.'**
  String get routeDeleteConfirmBody;

  /// No description provided for @routeRenameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nome da rota'**
  String get routeRenameTitle;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commonSave;

  /// No description provided for @commonMoreActions.
  ///
  /// In pt, this message translates to:
  /// **'Mais ações'**
  String get commonMoreActions;

  /// No description provided for @errorNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com o servidor. Confira a internet e tente de novo.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo.'**
  String get errorGeneric;

  /// No description provided for @routeAddAddressLabel.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar endereço'**
  String get routeAddAddressLabel;

  /// No description provided for @routeAddAddressHint.
  ///
  /// In pt, this message translates to:
  /// **'Rua, número e bairro'**
  String get routeAddAddressHint;

  /// No description provided for @routePasteList.
  ///
  /// In pt, this message translates to:
  /// **'Colar lista'**
  String get routePasteList;

  /// No description provided for @routeRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear rota'**
  String get routeRename;

  /// No description provided for @routeStopsHeader.
  ///
  /// In pt, this message translates to:
  /// **'Paradas'**
  String get routeStopsHeader;

  /// No description provided for @routeReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 endereço para conferir.} other{{count} endereços para conferir.}}'**
  String routeReviewTitle(int count);

  /// No description provided for @routeReviewBody.
  ///
  /// In pt, this message translates to:
  /// **'O pino pode estar fora da porta.'**
  String get routeReviewBody;

  /// No description provided for @routeContinue.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Adicione paradas} =1{Continuar com 1 parada} other{Continuar com {count} paradas}}'**
  String routeContinue(int count);

  /// No description provided for @routeEmptyStops.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma parada ainda. Digite um endereço acima ou cole a lista.'**
  String get routeEmptyStops;

  /// No description provided for @stopNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Não encontrado · conferir'**
  String get stopNotFound;

  /// No description provided for @pasteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Colar lista'**
  String get pasteTitle;

  /// No description provided for @pasteClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get pasteClear;

  /// No description provided for @pasteHelp.
  ///
  /// In pt, this message translates to:
  /// **'Um endereço por linha. Pode colar do WhatsApp do jeito que veio.'**
  String get pasteHelp;

  /// No description provided for @pasteFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Lista de endereços'**
  String get pasteFieldLabel;

  /// No description provided for @pasteHint.
  ///
  /// In pt, this message translates to:
  /// **'Cole aqui os endereços, um por linha'**
  String get pasteHint;

  /// No description provided for @pasteLines.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma linha} =1{1 linha} other{{count} linhas}}'**
  String pasteLines(int count);

  /// No description provided for @pasteAdd.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Adicionar} =1{Adicionar 1 endereço} other{Adicionar {count} endereços}}'**
  String pasteAdd(int count);

  /// No description provided for @pasteResult.
  ///
  /// In pt, this message translates to:
  /// **'{lines} viraram {stops}.'**
  String pasteResult(String lines, String stops);

  /// No description provided for @pasteResultGrouped.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 endereço repetido foi juntado.} other{{count} endereços repetidos foram juntados.}}'**
  String pasteResultGrouped(int count);

  /// No description provided for @stopEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar parada'**
  String get stopEditTitle;

  /// No description provided for @stopFieldAddress.
  ///
  /// In pt, this message translates to:
  /// **'Endereço'**
  String get stopFieldAddress;

  /// No description provided for @stopFieldComplements.
  ///
  /// In pt, this message translates to:
  /// **'Complementos (separe por vírgula)'**
  String get stopFieldComplements;

  /// No description provided for @stopFieldNotes.
  ///
  /// In pt, this message translates to:
  /// **'Observação'**
  String get stopFieldNotes;

  /// No description provided for @stopFieldPackages.
  ///
  /// In pt, this message translates to:
  /// **'Pacotes'**
  String get stopFieldPackages;

  /// No description provided for @stopFieldWindow.
  ///
  /// In pt, this message translates to:
  /// **'Janela de horário'**
  String get stopFieldWindow;

  /// No description provided for @stopWindowFrom.
  ///
  /// In pt, this message translates to:
  /// **'De'**
  String get stopWindowFrom;

  /// No description provided for @stopWindowTo.
  ///
  /// In pt, this message translates to:
  /// **'Até'**
  String get stopWindowTo;

  /// No description provided for @stopWindowNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem janela'**
  String get stopWindowNone;

  /// No description provided for @stopFieldPriority.
  ///
  /// In pt, this message translates to:
  /// **'Prioridade alta'**
  String get stopFieldPriority;

  /// No description provided for @stopPriorityHint.
  ///
  /// In pt, this message translates to:
  /// **'Tenta encaixar esta parada mais cedo na rota.'**
  String get stopPriorityHint;

  /// No description provided for @stopUngroup.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{Separar em {count} paradas}}'**
  String stopUngroup(int count);

  /// No description provided for @stopDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir parada'**
  String get stopDelete;

  /// No description provided for @commonLess.
  ///
  /// In pt, this message translates to:
  /// **'Menos'**
  String get commonLess;

  /// No description provided for @commonMore.
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get commonMore;

  /// No description provided for @errorRouteTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'Máximo de 250 paradas por rota.'**
  String get errorRouteTooLarge;

  /// No description provided for @errorInvalidState.
  ///
  /// In pt, this message translates to:
  /// **'Esta rota não pode ser editada agora.'**
  String get errorInvalidState;

  /// No description provided for @errorBudget.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para localizar agora. Tente mais tarde.'**
  String get errorBudget;

  /// No description provided for @errorValidation.
  ///
  /// In pt, this message translates to:
  /// **'Confira os dados e tente de novo.'**
  String get errorValidation;

  /// No description provided for @routeReviewAction.
  ///
  /// In pt, this message translates to:
  /// **'Revisar'**
  String get routeReviewAction;

  /// No description provided for @reviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conferindo'**
  String get reviewTitle;

  /// No description provided for @reviewClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar revisão'**
  String get reviewClose;

  /// No description provided for @reviewDragHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste o mapa até a porta'**
  String get reviewDragHint;

  /// No description provided for @reviewTagApprox.
  ///
  /// In pt, this message translates to:
  /// **'Posição aproximada'**
  String get reviewTagApprox;

  /// No description provided for @reviewTagNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Não encontrado'**
  String get reviewTagNotFound;

  /// No description provided for @reviewWhyStreet.
  ///
  /// In pt, this message translates to:
  /// **'Achamos a rua, mas não o número. Coloque o pino na porta certa e ele fica salvo para as próximas vezes.'**
  String get reviewWhyStreet;

  /// No description provided for @reviewWhyAmbiguous.
  ///
  /// In pt, this message translates to:
  /// **'Tem rua com este nome em mais de um bairro. Confira se é este o lugar.'**
  String get reviewWhyAmbiguous;

  /// No description provided for @reviewWhyNeighbor.
  ///
  /// In pt, this message translates to:
  /// **'Usamos um número vizinho. Confira se o pino está na porta.'**
  String get reviewWhyNeighbor;

  /// No description provided for @reviewWhyApprox.
  ///
  /// In pt, this message translates to:
  /// **'A posição pode estar fora da porta. Coloque o pino no lugar certo e ele fica salvo para as próximas vezes.'**
  String get reviewWhyApprox;

  /// No description provided for @reviewWhyNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos este endereço. Arraste o mapa até a porta, ou corrija o endereço.'**
  String get reviewWhyNotFound;

  /// No description provided for @reviewConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Está certo'**
  String get reviewConfirm;

  /// No description provided for @reviewUseHere.
  ///
  /// In pt, this message translates to:
  /// **'Usar esta posição'**
  String get reviewUseHere;

  /// No description provided for @reviewEditAddress.
  ///
  /// In pt, this message translates to:
  /// **'Editar endereço'**
  String get reviewEditAddress;

  /// No description provided for @reviewRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover parada'**
  String get reviewRemove;

  /// No description provided for @reviewDone.
  ///
  /// In pt, this message translates to:
  /// **'Tudo conferido.'**
  String get reviewDone;

  /// No description provided for @configTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antes de sair'**
  String get configTitle;

  /// No description provided for @configStart.
  ///
  /// In pt, this message translates to:
  /// **'PARTIDA'**
  String get configStart;

  /// No description provided for @configStartNone.
  ///
  /// In pt, this message translates to:
  /// **'Escolher partida'**
  String get configStartNone;

  /// No description provided for @configStartPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Endereço de onde você sai'**
  String get configStartPrompt;

  /// No description provided for @configEnd.
  ///
  /// In pt, this message translates to:
  /// **'CHEGADA'**
  String get configEnd;

  /// No description provided for @configEndNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem chegada'**
  String get configEndNone;

  /// No description provided for @configEndReturn.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get configEndReturn;

  /// No description provided for @configEndOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro lugar'**
  String get configEndOther;

  /// No description provided for @configEndPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Endereço de chegada'**
  String get configEndPrompt;

  /// No description provided for @configDeparture.
  ///
  /// In pt, this message translates to:
  /// **'Saída'**
  String get configDeparture;

  /// No description provided for @configDepartureHint.
  ///
  /// In pt, this message translates to:
  /// **'Os horários previstos partem daqui'**
  String get configDepartureHint;

  /// No description provided for @configNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get configNow;

  /// No description provided for @configStops.
  ///
  /// In pt, this message translates to:
  /// **'paradas'**
  String get configStops;

  /// No description provided for @configPackages.
  ///
  /// In pt, this message translates to:
  /// **'pacotes'**
  String get configPackages;

  /// No description provided for @configWindows.
  ///
  /// In pt, this message translates to:
  /// **'com horário'**
  String get configWindows;

  /// No description provided for @configOptimize.
  ///
  /// In pt, this message translates to:
  /// **'Otimizar rota'**
  String get configOptimize;

  /// No description provided for @configNeedStart.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a partida para otimizar.'**
  String get configNeedStart;

  /// No description provided for @configPlaceNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos esse endereço. Confira e tente de novo.'**
  String get configPlaceNotFound;

  /// No description provided for @optimizingOverline.
  ///
  /// In pt, this message translates to:
  /// **'OTIMIZANDO'**
  String get optimizingOverline;

  /// No description provided for @optimizingTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Achando a melhor ordem para 1 parada.} other{Achando a melhor ordem para {count} paradas.}}'**
  String optimizingTitle(int count);

  /// No description provided for @optimizingStepAddresses.
  ///
  /// In pt, this message translates to:
  /// **'Endereços no mapa'**
  String get optimizingStepAddresses;

  /// No description provided for @optimizingStepTimes.
  ///
  /// In pt, this message translates to:
  /// **'Tempo entre cada parada'**
  String get optimizingStepTimes;

  /// No description provided for @optimizingStepWindows.
  ///
  /// In pt, this message translates to:
  /// **'Encaixando janelas de horário…'**
  String get optimizingStepWindows;

  /// No description provided for @optimizingHint.
  ///
  /// In pt, this message translates to:
  /// **'Leva poucos segundos. Pode deixar o app aberto.'**
  String get optimizingHint;

  /// No description provided for @optimizingCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get optimizingCancel;

  /// No description provided for @optimizingDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto · ver a rota'**
  String get optimizingDone;

  /// No description provided for @optimizingFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para otimizar agora. Tente de novo em instantes.'**
  String get optimizingFailed;

  /// No description provided for @optimizedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rota otimizada'**
  String get optimizedTitle;

  /// No description provided for @optimizedDistance.
  ///
  /// In pt, this message translates to:
  /// **'distância'**
  String get optimizedDistance;

  /// No description provided for @optimizedDuration.
  ///
  /// In pt, this message translates to:
  /// **'duração'**
  String get optimizedDuration;

  /// No description provided for @optimizedEnd.
  ///
  /// In pt, this message translates to:
  /// **'término'**
  String get optimizedEnd;

  /// No description provided for @optimizedSaved.
  ///
  /// In pt, this message translates to:
  /// **'−{km}'**
  String optimizedSaved(String km);

  /// No description provided for @optimizedOutTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 parada ficou de fora.} other{{count} paradas ficaram de fora.}}'**
  String optimizedOutTitle(int count);

  /// No description provided for @optimizedOutBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja o motivo e resolva.'**
  String get optimizedOutBody;

  /// No description provided for @optimizedOutAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get optimizedOutAction;

  /// No description provided for @optimizedStale.
  ///
  /// In pt, this message translates to:
  /// **'A rota mudou depois de otimizar.'**
  String get optimizedStale;

  /// No description provided for @optimizedStaleBody.
  ///
  /// In pt, this message translates to:
  /// **'Reotimize para atualizar a ordem e os horários.'**
  String get optimizedStaleBody;

  /// No description provided for @optimizedReoptimize.
  ///
  /// In pt, this message translates to:
  /// **'Reotimizar'**
  String get optimizedReoptimize;

  /// No description provided for @optimizedReorder.
  ///
  /// In pt, this message translates to:
  /// **'Reordenar à mão'**
  String get optimizedReorder;

  /// No description provided for @optimizedEditStops.
  ///
  /// In pt, this message translates to:
  /// **'Editar paradas'**
  String get optimizedEditStops;

  /// No description provided for @optimizedStart.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar rota'**
  String get optimizedStart;

  /// No description provided for @optimizedFrom.
  ///
  /// In pt, this message translates to:
  /// **'Partida'**
  String get optimizedFrom;

  /// No description provided for @optimizedBackToStart.
  ///
  /// In pt, this message translates to:
  /// **'Volta ao início'**
  String get optimizedBackToStart;

  /// No description provided for @optimizedArrival.
  ///
  /// In pt, this message translates to:
  /// **'Chegada'**
  String get optimizedArrival;

  /// No description provided for @outTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fora da rota'**
  String get outTitle;

  /// No description provided for @outIntro.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 parada não coube. Resolva e reotimize.} other{{count} paradas não couberam. Resolva e reotimize.}}'**
  String outIntro(int count);

  /// No description provided for @outWindow.
  ///
  /// In pt, this message translates to:
  /// **'Janela {window}, mas a rota passa por ali fora desse horário.'**
  String outWindow(String window);

  /// No description provided for @outNoPin.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem posição no mapa. Coloque o pino e ela entra na rota.'**
  String get outNoPin;

  /// No description provided for @outUnreachable.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos caminho de carro até aqui. Confira o pino.'**
  String get outUnreachable;

  /// No description provided for @outChangeTime.
  ///
  /// In pt, this message translates to:
  /// **'Mudar horário'**
  String get outChangeTime;

  /// No description provided for @outRemoveWindow.
  ///
  /// In pt, this message translates to:
  /// **'Tirar a janela'**
  String get outRemoveWindow;

  /// No description provided for @outRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover da rota'**
  String get outRemove;

  /// No description provided for @outPlacePin.
  ///
  /// In pt, this message translates to:
  /// **'Colocar o pino'**
  String get outPlacePin;

  /// No description provided for @outContinue.
  ///
  /// In pt, this message translates to:
  /// **'Seguir sem elas'**
  String get outContinue;

  /// No description provided for @reorderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reordenar'**
  String get reorderTitle;

  /// No description provided for @reorderHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste para mudar a ordem. Os horários são recalculados.'**
  String get reorderHint;

  /// No description provided for @reorderSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar ordem'**
  String get reorderSave;

  /// No description provided for @permTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua localização, só com o app aberto.'**
  String get permTitle;

  /// No description provided for @permBenefit1.
  ///
  /// In pt, this message translates to:
  /// **'Partida da rota sem digitar nada'**
  String get permBenefit1;

  /// No description provided for @permBenefit2.
  ///
  /// In pt, this message translates to:
  /// **'Você no mapa durante as entregas'**
  String get permBenefit2;

  /// No description provided for @permBenefit3.
  ///
  /// In pt, this message translates to:
  /// **'Aviso quando chegar na parada'**
  String get permBenefit3;

  /// No description provided for @permPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição não sai do celular. Ninguém acompanha você.'**
  String get permPrivacy;

  /// No description provided for @permAllow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir localização'**
  String get permAllow;

  /// No description provided for @permNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get permNotNow;

  /// No description provided for @permDeniedForever.
  ///
  /// In pt, this message translates to:
  /// **'A localização está bloqueada para o Rotas. Libere nos ajustes do celular.'**
  String get permDeniedForever;

  /// No description provided for @permServiceOff.
  ///
  /// In pt, this message translates to:
  /// **'A localização do celular está desligada.'**
  String get permServiceOff;

  /// No description provided for @permOpenSettings.
  ///
  /// In pt, this message translates to:
  /// **'Abrir ajustes'**
  String get permOpenSettings;

  /// No description provided for @permNoFix.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para pegar sua posição agora. Tente de novo ou digite o endereço.'**
  String get permNoFix;

  /// No description provided for @configUseLocation.
  ///
  /// In pt, this message translates to:
  /// **'Usar minha localização'**
  String get configUseLocation;

  /// No description provided for @configTypeAddress.
  ///
  /// In pt, this message translates to:
  /// **'Digitar endereço'**
  String get configTypeAddress;

  /// No description provided for @configMyLocation.
  ///
  /// In pt, this message translates to:
  /// **'Minha localização'**
  String get configMyLocation;

  /// No description provided for @configLocating.
  ///
  /// In pt, this message translates to:
  /// **'Pegando sua posição…'**
  String get configLocating;

  /// No description provided for @loginTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua rota do dia, na ordem certa.'**
  String get loginTitle;

  /// No description provided for @loginBody.
  ///
  /// In pt, this message translates to:
  /// **'Cole a lista, otimize e saia entregando.'**
  String get loginBody;

  /// No description provided for @loginGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get loginGoogle;

  /// No description provided for @loginApple.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Apple'**
  String get loginApple;

  /// No description provided for @loginEmail.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com e-mail'**
  String get loginEmail;

  /// No description provided for @loginTermsPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Ao continuar, você aceita os '**
  String get loginTermsPrefix;

  /// No description provided for @loginTerms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get loginTerms;

  /// No description provided for @loginTermsAnd.
  ///
  /// In pt, this message translates to:
  /// **' e a '**
  String get loginTermsAnd;

  /// No description provided for @loginPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get loginPrivacy;

  /// No description provided for @languageName.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get languageName;

  /// No description provided for @languageSystem.
  ///
  /// In pt, this message translates to:
  /// **'Idioma do celular'**
  String get languageSystem;

  /// No description provided for @languagePick.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languagePick;

  /// No description provided for @emailTitleSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com e-mail'**
  String get emailTitleSignIn;

  /// No description provided for @emailTitleSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get emailTitleSignUp;

  /// No description provided for @emailField.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailField;

  /// No description provided for @passwordField.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get passwordField;

  /// No description provided for @passwordHint.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de 6 caracteres'**
  String get passwordHint;

  /// No description provided for @emailSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get emailSignIn;

  /// No description provided for @emailSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get emailSignUp;

  /// No description provided for @emailToSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Não tem conta? Criar conta'**
  String get emailToSignUp;

  /// No description provided for @emailToSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Já tem conta? Entrar'**
  String get emailToSignIn;

  /// No description provided for @emailForgot.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci a senha'**
  String get emailForgot;

  /// No description provided for @emailResetSent.
  ///
  /// In pt, this message translates to:
  /// **'Se esse e-mail tiver conta, enviamos um link para criar uma senha nova.'**
  String get emailResetSent;

  /// No description provided for @authErrorInvalid.
  ///
  /// In pt, this message translates to:
  /// **'E-mail ou senha incorretos.'**
  String get authErrorInvalid;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma conta com esse e-mail. Entre com ele.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeak.
  ///
  /// In pt, this message translates to:
  /// **'Senha fraca: use pelo menos 6 caracteres.'**
  String get authErrorWeak;

  /// No description provided for @authErrorEmail.
  ///
  /// In pt, this message translates to:
  /// **'Esse e-mail não parece válido.'**
  String get authErrorEmail;

  /// No description provided for @authErrorTooMany.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Espere um pouco e tente de novo.'**
  String get authErrorTooMany;

  /// No description provided for @authErrorNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Confira a internet.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para entrar agora. Tente de novo.'**
  String get authErrorUnknown;

  /// No description provided for @accountMenu.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get accountMenu;

  /// No description provided for @signOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get signOut;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsPlanFree.
  ///
  /// In pt, this message translates to:
  /// **'Grátis'**
  String get settingsPlanFree;

  /// No description provided for @settingsOnStreet.
  ///
  /// In pt, this message translates to:
  /// **'NA RUA'**
  String get settingsOnStreet;

  /// No description provided for @settingsNavApp.
  ///
  /// In pt, this message translates to:
  /// **'App de navegação'**
  String get settingsNavApp;

  /// No description provided for @settingsServiceTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo em cada parada'**
  String get settingsServiceTime;

  /// No description provided for @settingsDistance.
  ///
  /// In pt, this message translates to:
  /// **'Distância'**
  String get settingsDistance;

  /// No description provided for @settingsLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @navAuto.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get navAuto;

  /// No description provided for @navWaze.
  ///
  /// In pt, this message translates to:
  /// **'Waze'**
  String get navWaze;

  /// No description provided for @navGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Google Maps'**
  String get navGoogle;

  /// No description provided for @navApple.
  ///
  /// In pt, this message translates to:
  /// **'Apple Maps'**
  String get navApple;

  /// No description provided for @unitsKm.
  ///
  /// In pt, this message translates to:
  /// **'Quilômetros'**
  String get unitsKm;

  /// No description provided for @unitsMi.
  ///
  /// In pt, this message translates to:
  /// **'Milhas'**
  String get unitsMi;

  /// No description provided for @minutesShort.
  ///
  /// In pt, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @serviceTimeHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale para as paradas que você adicionar daqui pra frente.'**
  String get serviceTimeHint;

  /// No description provided for @settingsSubscription.
  ///
  /// In pt, this message translates to:
  /// **'ASSINATURA'**
  String get settingsSubscription;

  /// No description provided for @settingsPlanFreeRow.
  ///
  /// In pt, this message translates to:
  /// **'Plano grátis'**
  String get settingsPlanFreeRow;

  /// No description provided for @settingsRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar compras'**
  String get settingsRestore;

  /// No description provided for @settingsYourData.
  ///
  /// In pt, this message translates to:
  /// **'SEUS DADOS'**
  String get settingsYourData;

  /// No description provided for @settingsExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar meus dados'**
  String get settingsExport;

  /// No description provided for @settingsExportFormat.
  ///
  /// In pt, this message translates to:
  /// **'JSON'**
  String get settingsExportFormat;

  /// No description provided for @settingsDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get settingsDelete;

  /// No description provided for @deleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir sua conta?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Suas rotas e paradas são apagadas na hora e a conta deixa de existir. Não dá para desfazer.'**
  String get deleteBody;

  /// No description provided for @deleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir para sempre'**
  String get deleteConfirm;

  /// No description provided for @deleteDone.
  ///
  /// In pt, this message translates to:
  /// **'Conta excluída.'**
  String get deleteDone;

  /// No description provided for @settingsVersion.
  ///
  /// In pt, this message translates to:
  /// **'versão {version}'**
  String settingsVersion(String version);

  /// No description provided for @exportSubject.
  ///
  /// In pt, this message translates to:
  /// **'Meus dados do Rotas'**
  String get exportSubject;

  /// No description provided for @suggestExact.
  ///
  /// In pt, this message translates to:
  /// **'número confirmado'**
  String get suggestExact;

  /// No description provided for @suggestApprox.
  ///
  /// In pt, this message translates to:
  /// **'número aproximado'**
  String get suggestApprox;

  /// No description provided for @suggestStreet.
  ///
  /// In pt, this message translates to:
  /// **'escolha e digite o número'**
  String get suggestStreet;

  /// No description provided for @runProgress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total}'**
  String runProgress(int done, int total);

  /// No description provided for @runEndsAt.
  ///
  /// In pt, this message translates to:
  /// **'fim {time}'**
  String runEndsAt(String time);

  /// No description provided for @runNextStop.
  ///
  /// In pt, this message translates to:
  /// **'Próxima parada'**
  String get runNextStop;

  /// No description provided for @runEtaCaption.
  ///
  /// In pt, this message translates to:
  /// **'previsto'**
  String get runEtaCaption;

  /// No description provided for @runNavigate.
  ///
  /// In pt, this message translates to:
  /// **'Navegar'**
  String get runNavigate;

  /// No description provided for @runNavigateIn.
  ///
  /// In pt, this message translates to:
  /// **'no {app}'**
  String runNavigateIn(String app);

  /// No description provided for @runNavigateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o app de navegação.'**
  String get runNavigateFailed;

  /// No description provided for @runDelivered.
  ///
  /// In pt, this message translates to:
  /// **'Entregue'**
  String get runDelivered;

  /// No description provided for @runNotDelivered.
  ///
  /// In pt, this message translates to:
  /// **'Não entregue'**
  String get runNotDelivered;

  /// No description provided for @runSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get runSkip;

  /// No description provided for @runSkipped.
  ///
  /// In pt, this message translates to:
  /// **'Pulada'**
  String get runSkipped;

  /// No description provided for @runReoptimize.
  ///
  /// In pt, this message translates to:
  /// **'Reotimizar'**
  String get runReoptimize;

  /// No description provided for @runFinishDay.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar dia'**
  String get runFinishDay;

  /// No description provided for @runArrived.
  ///
  /// In pt, this message translates to:
  /// **'Chegou? Está a {meters} m.'**
  String runArrived(int meters);

  /// No description provided for @runMarkDelivered.
  ///
  /// In pt, this message translates to:
  /// **'Marcar entregue'**
  String get runMarkDelivered;

  /// No description provided for @runPendingSync.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 ação esperando sinal} other{{count} ações esperando sinal}}'**
  String runPendingSync(int count);

  /// No description provided for @runUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get runUndo;

  /// No description provided for @runDoneDelivered.
  ///
  /// In pt, this message translates to:
  /// **'Parada {n} entregue'**
  String runDoneDelivered(int n);

  /// No description provided for @runDoneFailed.
  ///
  /// In pt, this message translates to:
  /// **'Parada {n}: não entregue'**
  String runDoneFailed(int n);

  /// No description provided for @runDoneSkipped.
  ///
  /// In pt, this message translates to:
  /// **'Parada {n} pulada'**
  String runDoneSkipped(int n);

  /// No description provided for @reasonAbsent.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém atendeu'**
  String get reasonAbsent;

  /// No description provided for @reasonNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Endereço não encontrado'**
  String get reasonNotFound;

  /// No description provided for @reasonRefused.
  ///
  /// In pt, this message translates to:
  /// **'Recusado'**
  String get reasonRefused;

  /// No description provided for @reasonOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro motivo'**
  String get reasonOther;

  /// No description provided for @runFinishTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o dia?'**
  String get runFinishTitle;

  /// No description provided for @runFinishBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Todas as paradas foram feitas.} =1{1 parada ainda está pendente e fica assim.} other{{count} paradas ainda estão pendentes e ficam assim.}}'**
  String runFinishBody(int count);

  /// No description provided for @runFinishConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get runFinishConfirm;

  /// No description provided for @runReoptimizing.
  ///
  /// In pt, this message translates to:
  /// **'Reotimizando o que falta…'**
  String get runReoptimizing;

  /// No description provided for @runReoptimizeOffline.
  ///
  /// In pt, this message translates to:
  /// **'Para reotimizar é preciso sinal. Suas entregas estão guardadas.'**
  String get runReoptimizeOffline;

  /// No description provided for @runReoptimizeFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para reotimizar agora. Tente de novo.'**
  String get runReoptimizeFailed;

  /// No description provided for @runNoLocation.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos sua posição. Confira o GPS.'**
  String get runNoLocation;

  /// No description provided for @runCompleteBody.
  ///
  /// In pt, this message translates to:
  /// **'{delivered} entregues · {failed} não entregues · {skipped} puladas'**
  String runCompleteBody(int delivered, int failed, int skipped);

  /// No description provided for @runBackToRoutes.
  ///
  /// In pt, this message translates to:
  /// **'Voltar às rotas'**
  String get runBackToRoutes;

  /// No description provided for @runNoNext.
  ///
  /// In pt, this message translates to:
  /// **'Não sobrou parada pendente na ordem.'**
  String get runNoNext;

  /// No description provided for @runStops.
  ///
  /// In pt, this message translates to:
  /// **'Paradas'**
  String get runStops;

  /// No description provided for @runNotSaved.
  ///
  /// In pt, this message translates to:
  /// **'Esta rota não está guardada no celular. Conecte-se à internet para abrir.'**
  String get runNotSaved;

  /// No description provided for @homeRunning.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento: {name}'**
  String homeRunning(String name);

  /// No description provided for @homeContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get homeContinue;

  /// No description provided for @proofTitle.
  ///
  /// In pt, this message translates to:
  /// **'Comprovante'**
  String get proofTitle;

  /// No description provided for @proofClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get proofClose;

  /// No description provided for @proofTakePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get proofTakePhoto;

  /// No description provided for @proofPhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'Opcional · porta, pacote ou quem recebeu'**
  String get proofPhotoHint;

  /// No description provided for @proofRetake.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get proofRetake;

  /// No description provided for @proofRemovePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get proofRemovePhoto;

  /// No description provided for @proofAddPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get proofAddPhoto;

  /// No description provided for @proofCameraFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a câmera.'**
  String get proofCameraFailed;

  /// No description provided for @proofNote.
  ///
  /// In pt, this message translates to:
  /// **'Observação'**
  String get proofNote;

  /// No description provided for @proofNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: deixado com o porteiro Jorge'**
  String get proofNoteHint;

  /// No description provided for @proofNoteOptional.
  ///
  /// In pt, this message translates to:
  /// **'Observação (opcional)'**
  String get proofNoteOptional;

  /// No description provided for @proofWhatHappened.
  ///
  /// In pt, this message translates to:
  /// **'O que aconteceu?'**
  String get proofWhatHappened;

  /// No description provided for @proofConfirmNext.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar e ir para a {n}'**
  String proofConfirmNext(int n);

  /// No description provided for @proofRegisterNext.
  ///
  /// In pt, this message translates to:
  /// **'Registrar e ir para a {n}'**
  String proofRegisterNext(int n);

  /// No description provided for @proofConfirmLast.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar e concluir'**
  String get proofConfirmLast;

  /// No description provided for @proofRegisterLast.
  ///
  /// In pt, this message translates to:
  /// **'Registrar e concluir'**
  String get proofRegisterLast;

  /// No description provided for @proofSavedOffline.
  ///
  /// In pt, this message translates to:
  /// **'Salvo no aparelho. Sobe quando o sinal voltar.'**
  String get proofSavedOffline;

  /// No description provided for @settingsProofOnDelivery.
  ///
  /// In pt, this message translates to:
  /// **'Comprovante na entrega'**
  String get settingsProofOnDelivery;

  /// No description provided for @settingsProofOnDeliveryHint.
  ///
  /// In pt, this message translates to:
  /// **'Ao tocar em Entregue, abre foto e observação'**
  String get settingsProofOnDeliveryHint;

  /// No description provided for @summaryClosed.
  ///
  /// In pt, this message translates to:
  /// **'Dia fechado.'**
  String get summaryClosed;

  /// No description provided for @summaryDeliveredOf.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{de 1 parada\nentregue} other{de {total} paradas\nentregues}}'**
  String summaryDeliveredOf(int total);

  /// No description provided for @summaryDistance.
  ///
  /// In pt, this message translates to:
  /// **'Distância'**
  String get summaryDistance;

  /// No description provided for @summaryTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo na rua'**
  String get summaryTime;

  /// No description provided for @summarySaved.
  ///
  /// In pt, this message translates to:
  /// **'a menos do que rodando na ordem da lista'**
  String get summarySaved;

  /// No description provided for @summaryNotDelivered.
  ///
  /// In pt, this message translates to:
  /// **'Não entregues'**
  String get summaryNotDelivered;

  /// No description provided for @summaryNotVisited.
  ///
  /// In pt, this message translates to:
  /// **'Não visitada'**
  String get summaryNotVisited;

  /// No description provided for @summaryDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar para amanhã'**
  String get summaryDuplicate;

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @paywallStopsLabel.
  ///
  /// In pt, this message translates to:
  /// **'paradas por rota'**
  String get paywallStopsLabel;

  /// No description provided for @paywallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rota do tamanho do seu dia.'**
  String get paywallTitle;

  /// No description provided for @paywallReasonStops.
  ///
  /// In pt, this message translates to:
  /// **'O plano grátis vai até {limit} paradas por rota.'**
  String paywallReasonStops(int limit);

  /// No description provided for @paywallReasonOptimizations.
  ///
  /// In pt, this message translates to:
  /// **'A otimização grátis de hoje já foi usada.'**
  String get paywallReasonOptimizations;

  /// No description provided for @paywallBenefitStops.
  ///
  /// In pt, this message translates to:
  /// **'Até {max} paradas por rota'**
  String paywallBenefitStops(int max);

  /// No description provided for @paywallBenefitStopsHint.
  ///
  /// In pt, this message translates to:
  /// **'Endereços repetidos contam como uma só.'**
  String get paywallBenefitStopsHint;

  /// No description provided for @paywallBenefitOptimize.
  ///
  /// In pt, this message translates to:
  /// **'Otimize quantas vezes precisar'**
  String get paywallBenefitOptimize;

  /// No description provided for @paywallBenefitOptimizeHint.
  ///
  /// In pt, this message translates to:
  /// **'Cliente mudou o horário? Reotimiza no meio da rota.'**
  String get paywallBenefitOptimizeHint;

  /// No description provided for @paywallBenefitTrial.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias grátis no seu dia real'**
  String paywallBenefitTrial(int days);

  /// No description provided for @paywallBenefitTrialHint.
  ///
  /// In pt, this message translates to:
  /// **'Testa com a sua rota antes de pagar.'**
  String get paywallBenefitTrialHint;

  /// No description provided for @paywallPlanName.
  ///
  /// In pt, this message translates to:
  /// **'Pro mensal'**
  String get paywallPlanName;

  /// No description provided for @paywallCancelAnytime.
  ///
  /// In pt, this message translates to:
  /// **'Cancele na loja quando quiser'**
  String get paywallCancelAnytime;

  /// No description provided for @paywallPerMonth.
  ///
  /// In pt, this message translates to:
  /// **'por mês, após o teste'**
  String get paywallPerMonth;

  /// No description provided for @paywallStartTrial.
  ///
  /// In pt, this message translates to:
  /// **'Começar {days} dias grátis'**
  String paywallStartTrial(int days);

  /// No description provided for @paywallPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get paywallPrivacy;

  /// No description provided for @paywallTerms.
  ///
  /// In pt, this message translates to:
  /// **'Termos'**
  String get paywallTerms;

  /// No description provided for @paywallWelcome.
  ///
  /// In pt, this message translates to:
  /// **'Pronto! Você é Pro.'**
  String get paywallWelcome;

  /// No description provided for @paywallNothingToRestore.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma assinatura encontrada nesta conta.'**
  String get paywallNothingToRestore;

  /// No description provided for @paywallStoreError.
  ///
  /// In pt, this message translates to:
  /// **'A loja não respondeu. Tente de novo.'**
  String get paywallStoreError;

  /// No description provided for @paywallFakeNote.
  ///
  /// In pt, this message translates to:
  /// **'Compra simulada (desenvolvimento)'**
  String get paywallFakeNote;

  /// No description provided for @routeStopsOfLimit.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {limit} paradas'**
  String routeStopsOfLimit(int count, int limit);

  /// No description provided for @settingsPlanPro.
  ///
  /// In pt, this message translates to:
  /// **'Pro'**
  String get settingsPlanPro;

  /// No description provided for @settingsPlanProUntil.
  ///
  /// In pt, this message translates to:
  /// **'Pro até {date}'**
  String settingsPlanProUntil(String date);

  /// No description provided for @settingsPlanTrialUntil.
  ///
  /// In pt, this message translates to:
  /// **'Teste grátis até {date}'**
  String settingsPlanTrialUntil(String date);

  /// No description provided for @settingsSeePro.
  ///
  /// In pt, this message translates to:
  /// **'Ver o Pro'**
  String get settingsSeePro;

  /// No description provided for @deleteBodyPro.
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura Pro continua na loja: cancele no Google Play para não ser cobrado.'**
  String get deleteBodyPro;

  /// No description provided for @errorPlanLimit.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano não permite isso.'**
  String get errorPlanLimit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
