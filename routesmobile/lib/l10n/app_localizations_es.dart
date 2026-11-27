// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Rotas';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonRetry => 'Intentar de nuevo';

  @override
  String packagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes',
      one: '1 paquete',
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
      zero: 'Ninguna parada',
    );
    return '$_temp0';
  }

  @override
  String stopLocating(String address) {
    return 'Ubicando $address…';
  }

  @override
  String get stopReviewHint => 'Posición aproximada · revisar';

  @override
  String get devComponentsTitle => 'Componentes';

  @override
  String get routesTitle => 'Rutas';

  @override
  String get routesNew => 'Nueva ruta';

  @override
  String get routesCreateFirst => 'Crear primera ruta';

  @override
  String get routesEmptyTitle => 'Todavía no hay rutas.';

  @override
  String get routesEmptyBody => 'La primera sale en menos de un minuto.';

  @override
  String get routesEmptyStep1Title => 'Agrega las direcciones';

  @override
  String get routesEmptyStep1Body => 'Escríbelas o pega la lista de WhatsApp';

  @override
  String get routesEmptyStep2Title => 'Revisa las dudosas';

  @override
  String get routesEmptyStep2Body =>
      'Solo las que la app no encontró con certeza';

  @override
  String get routesEmptyStep3Title => 'Optimiza y sal';

  @override
  String get routesEmptyStep3Body => 'El orden y los horarios quedan listos';

  @override
  String get routesSectionAll => 'Tus rutas';

  @override
  String get routeNotOptimized => 'aún sin optimizar';

  @override
  String routeDefaultName(String date) {
    return 'Ruta del $date';
  }

  @override
  String get routeStatusDraft => 'Borrador';

  @override
  String get routeStatusOptimizing => 'Optimizando';

  @override
  String get routeStatusOptimized => 'Optimizada';

  @override
  String get routeStatusInProgress => 'En curso';

  @override
  String get routeStatusDone => 'Terminada';

  @override
  String get routeActionRename => 'Renombrar';

  @override
  String get routeActionDuplicate => 'Duplicar';

  @override
  String get routeActionDelete => 'Eliminar';

  @override
  String routeDeleteConfirmTitle(String name) {
    return '¿Eliminar “$name”?';
  }

  @override
  String get routeDeleteConfirmBody =>
      'La ruta y sus paradas se borran del teléfono y del servidor.';

  @override
  String get routeRenameTitle => 'Nombre de la ruta';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonMoreActions => 'Más acciones';

  @override
  String get errorNetwork =>
      'No hay conexión con el servidor. Revisa internet e inténtalo de nuevo.';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get routeAddAddressLabel => 'Agregar dirección';

  @override
  String get routeAddAddressHint => 'Calle, número y barrio';

  @override
  String get routePasteList => 'Pegar lista';

  @override
  String get routeRename => 'Renombrar ruta';

  @override
  String get routeStopsHeader => 'Paradas';

  @override
  String routeReviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count direcciones para revisar.',
      one: '1 dirección para revisar.',
    );
    return '$_temp0';
  }

  @override
  String get routeReviewBody => 'El pin puede no estar en la puerta.';

  @override
  String routeContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar con $count paradas',
      one: 'Continuar con 1 parada',
      zero: 'Agrega paradas',
    );
    return '$_temp0';
  }

  @override
  String get routeEmptyStops =>
      'Todavía no hay paradas. Escribe una dirección arriba o pega la lista.';

  @override
  String get stopNotFound => 'No encontrada · revisar';

  @override
  String get pasteTitle => 'Pegar lista';

  @override
  String get pasteClear => 'Borrar';

  @override
  String get pasteHelp =>
      'Una dirección por línea. Pégala de WhatsApp tal como llegó.';

  @override
  String get pasteFieldLabel => 'Lista de direcciones';

  @override
  String get pasteHint => 'Pega aquí las direcciones, una por línea';

  @override
  String pasteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas',
      one: '1 línea',
      zero: 'Ninguna línea',
    );
    return '$_temp0';
  }

  @override
  String pasteAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count direcciones',
      one: 'Agregar 1 dirección',
      zero: 'Agregar',
    );
    return '$_temp0';
  }

  @override
  String pasteResult(String lines, String stops) {
    return '$lines se convirtieron en $stops.';
  }

  @override
  String pasteResultGrouped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se unieron $count direcciones repetidas.',
      one: 'Se unió 1 dirección repetida.',
    );
    return '$_temp0';
  }

  @override
  String get stopEditTitle => 'Editar parada';

  @override
  String get stopFieldAddress => 'Dirección';

  @override
  String get stopFieldComplements => 'Complementos (separa con comas)';

  @override
  String get stopFieldNotes => 'Nota';

  @override
  String get stopFieldPackages => 'Paquetes';

  @override
  String get stopFieldWindow => 'Horario de entrega';

  @override
  String get stopWindowFrom => 'Desde';

  @override
  String get stopWindowTo => 'Hasta';

  @override
  String get stopWindowNone => 'Sin horario';

  @override
  String get stopFieldPriority => 'Prioridad alta';

  @override
  String get stopPriorityHint =>
      'Intenta poner esta parada más temprano en la ruta.';

  @override
  String stopUngroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Separar en $count paradas',
    );
    return '$_temp0';
  }

  @override
  String get stopDelete => 'Eliminar parada';

  @override
  String get commonLess => 'Menos';

  @override
  String get commonMore => 'Más';

  @override
  String get errorRouteTooLarge => 'Una ruta admite hasta 250 paradas.';

  @override
  String get errorInvalidState => 'Esta ruta no se puede editar ahora.';

  @override
  String get errorBudget =>
      'No se pudieron ubicar las direcciones ahora. Inténtalo más tarde.';

  @override
  String get errorValidation => 'Revisa los datos e inténtalo de nuevo.';

  @override
  String get routeReviewAction => 'Revisar';

  @override
  String get reviewTitle => 'Revisando';

  @override
  String get reviewClose => 'Cerrar revisión';

  @override
  String get reviewDragHint => 'Arrastra el mapa hasta la puerta';

  @override
  String get reviewTagApprox => 'Posición aproximada';

  @override
  String get reviewTagNotFound => 'No encontrada';

  @override
  String get reviewWhyStreet =>
      'Encontramos la calle, pero no el número. Pon el pin en la puerta correcta y queda guardado para la próxima vez.';

  @override
  String get reviewWhyAmbiguous =>
      'Hay una calle con este nombre en más de un barrio. Revisa que sea este el lugar.';

  @override
  String get reviewWhyNeighbor =>
      'Usamos un número vecino. Revisa que el pin esté en la puerta.';

  @override
  String get reviewWhyApprox =>
      'La posición puede no estar en la puerta. Pon el pin en el lugar correcto y queda guardado para la próxima vez.';

  @override
  String get reviewWhyNotFound =>
      'No encontramos esta dirección. Arrastra el mapa hasta la puerta o corrige la dirección.';

  @override
  String get reviewConfirm => 'Está bien';

  @override
  String get reviewUseHere => 'Usar esta posición';

  @override
  String get reviewEditAddress => 'Editar dirección';

  @override
  String get reviewRemove => 'Quitar parada';

  @override
  String get reviewDone => 'Todo revisado.';

  @override
  String get configTitle => 'Antes de salir';

  @override
  String get configStart => 'SALIDA';

  @override
  String get configStartNone => 'Elegir salida';

  @override
  String get configStartPrompt => 'Dirección desde donde sales';

  @override
  String get configEnd => 'LLEGADA';

  @override
  String get configEndNone => 'Sin llegada';

  @override
  String get configEndReturn => 'Volver al inicio';

  @override
  String get configEndOther => 'Otro lugar';

  @override
  String get configEndPrompt => 'Dirección de llegada';

  @override
  String get configDeparture => 'Hora de salida';

  @override
  String get configDepartureHint => 'Los horarios previstos parten de aquí';

  @override
  String get configNow => 'Ahora';

  @override
  String get configStops => 'paradas';

  @override
  String get configPackages => 'paquetes';

  @override
  String get configWindows => 'con horario';

  @override
  String get configOptimize => 'Optimizar ruta';

  @override
  String get configNeedStart => 'Elige la salida para optimizar.';

  @override
  String get configPlaceNotFound =>
      'No encontramos esa dirección. Revísala e inténtalo de nuevo.';

  @override
  String get optimizingOverline => 'OPTIMIZANDO';

  @override
  String optimizingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buscando el mejor orden para $count paradas.',
      one: 'Buscando el mejor orden para 1 parada.',
    );
    return '$_temp0';
  }

  @override
  String get optimizingStepAddresses => 'Direcciones en el mapa';

  @override
  String get optimizingStepTimes => 'Tiempo entre paradas';

  @override
  String get optimizingStepWindows => 'Ajustando horarios de entrega…';

  @override
  String get optimizingHint =>
      'Tarda unos segundos. Puedes dejar la app abierta.';

  @override
  String get optimizingCancel => 'Cancelar';

  @override
  String get optimizingDone => 'Listo · ver la ruta';

  @override
  String get optimizingFailed =>
      'No se pudo optimizar ahora. Inténtalo de nuevo en un momento.';

  @override
  String get optimizedTitle => 'Ruta optimizada';

  @override
  String get optimizedDistance => 'distancia';

  @override
  String get optimizedDuration => 'duración';

  @override
  String get optimizedEnd => 'fin';

  @override
  String optimizedSaved(String km) {
    return '−$km';
  }

  @override
  String optimizedOutTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas quedaron fuera.',
      one: '1 parada quedó fuera.',
    );
    return '$_temp0';
  }

  @override
  String get optimizedOutBody => 'Mira el motivo y resuélvelo.';

  @override
  String get optimizedOutAction => 'Ver';

  @override
  String get optimizedStale => 'La ruta cambió después de optimizar.';

  @override
  String get optimizedStaleBody =>
      'Vuelve a optimizar para actualizar el orden y los horarios.';

  @override
  String get optimizedReoptimize => 'Reoptimizar';

  @override
  String get optimizedReorder => 'Reordenar a mano';

  @override
  String get optimizedEditStops => 'Editar paradas';

  @override
  String get optimizedStart => 'Iniciar ruta';

  @override
  String get optimizedFrom => 'Salida';

  @override
  String get optimizedBackToStart => 'Volver al inicio';

  @override
  String get optimizedArrival => 'Llegada';

  @override
  String get outTitle => 'Fuera de la ruta';

  @override
  String outIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas no cupieron. Resuélvelas y reoptimiza.',
      one: '1 parada no cupo. Resuélvela y reoptimiza.',
    );
    return '$_temp0';
  }

  @override
  String outWindow(String window) {
    return 'Horario $window, pero la ruta pasa por ahí fuera de ese horario.';
  }

  @override
  String get outNoPin =>
      'Todavía sin posición en el mapa. Pon el pin y entra en la ruta.';

  @override
  String get outUnreachable =>
      'No encontramos camino en auto hasta aquí. Revisa el pin.';

  @override
  String get outChangeTime => 'Cambiar horario';

  @override
  String get outRemoveWindow => 'Quitar horario';

  @override
  String get outRemove => 'Quitar de la ruta';

  @override
  String get outPlacePin => 'Poner el pin';

  @override
  String get outContinue => 'Seguir sin ellas';

  @override
  String get reorderTitle => 'Reordenar';

  @override
  String get reorderHint =>
      'Arrastra para cambiar el orden. Los horarios se recalculan.';

  @override
  String get reorderSave => 'Guardar orden';

  @override
  String get permTitle => 'Tu ubicación, solo con la app abierta.';

  @override
  String get permBenefit1 => 'Salida de la ruta sin escribir nada';

  @override
  String get permBenefit2 => 'Tú en el mapa durante las entregas';

  @override
  String get permBenefit3 => 'Aviso al llegar a la parada';

  @override
  String get permPrivacy => 'Tu posición no sale del teléfono. Nadie te sigue.';

  @override
  String get permAllow => 'Permitir ubicación';

  @override
  String get permNotNow => 'Ahora no';

  @override
  String get permDeniedForever =>
      'La ubicación está bloqueada para Rotas. Actívala en los ajustes del teléfono.';

  @override
  String get permServiceOff => 'La ubicación del teléfono está apagada.';

  @override
  String get permOpenSettings => 'Abrir ajustes';

  @override
  String get permNoFix =>
      'No pudimos obtener tu posición ahora. Inténtalo de nuevo o escribe la dirección.';

  @override
  String get configUseLocation => 'Usar mi ubicación';

  @override
  String get configTypeAddress => 'Escribir dirección';

  @override
  String get configMyLocation => 'Mi ubicación';

  @override
  String get configLocating => 'Obteniendo tu posición…';

  @override
  String get loginTitle => 'Tu ruta del día, en el orden correcto.';

  @override
  String get loginBody => 'Pega la lista, optimiza y sal a entregar.';

  @override
  String get loginGoogle => 'Continuar con Google';

  @override
  String get loginApple => 'Continuar con Apple';

  @override
  String get loginEmail => 'Entrar con correo';

  @override
  String get loginTermsPrefix => 'Al continuar, aceptas los ';

  @override
  String get loginTerms => 'Términos de uso';

  @override
  String get loginTermsAnd => ' y la ';

  @override
  String get loginPrivacy => 'Política de privacidad';

  @override
  String get languageName => 'Español';

  @override
  String get languageSystem => 'Idioma del teléfono';

  @override
  String get languagePick => 'Idioma';

  @override
  String get emailTitleSignIn => 'Entrar con correo';

  @override
  String get emailTitleSignUp => 'Crear cuenta';

  @override
  String get emailField => 'Correo';

  @override
  String get passwordField => 'Contraseña';

  @override
  String get passwordHint => 'Mínimo 6 caracteres';

  @override
  String get emailSignIn => 'Entrar';

  @override
  String get emailSignUp => 'Crear cuenta';

  @override
  String get emailToSignUp => '¿No tienes cuenta? Crear cuenta';

  @override
  String get emailToSignIn => '¿Ya tienes cuenta? Entrar';

  @override
  String get emailForgot => 'Olvidé mi contraseña';

  @override
  String get emailResetSent =>
      'Si este correo tiene cuenta, enviamos un enlace para crear una contraseña nueva.';

  @override
  String get authErrorInvalid => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorEmailInUse =>
      'Ya existe una cuenta con este correo. Entra con ella.';

  @override
  String get authErrorWeak => 'Contraseña débil: usa al menos 6 caracteres.';

  @override
  String get authErrorEmail => 'Este correo no parece válido.';

  @override
  String get authErrorTooMany =>
      'Demasiados intentos. Espera un poco e inténtalo de nuevo.';

  @override
  String get authErrorNetwork => 'Sin conexión. Revisa internet.';

  @override
  String get authErrorUnknown =>
      'No pudimos iniciar sesión ahora. Inténtalo de nuevo.';

  @override
  String get accountMenu => 'Cuenta';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsPlanFree => 'Gratis';

  @override
  String get settingsOnStreet => 'EN LA CALLE';

  @override
  String get settingsNavApp => 'App de navegación';

  @override
  String get settingsServiceTime => 'Tiempo en cada parada';

  @override
  String get settingsDistance => 'Distancia';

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
  String get unitsKm => 'Kilómetros';

  @override
  String get unitsMi => 'Millas';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get serviceTimeHint =>
      'Vale para las paradas que agregues de ahora en adelante.';

  @override
  String get settingsSubscription => 'SUSCRIPCIÓN';

  @override
  String get settingsPlanFreeRow => 'Plan gratis';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsYourData => 'TUS DATOS';

  @override
  String get settingsExport => 'Exportar mis datos';

  @override
  String get settingsExportFormat => 'JSON';

  @override
  String get settingsDelete => 'Eliminar cuenta';

  @override
  String get deleteTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteBody =>
      'Tus rutas y paradas se borran en el acto y la cuenta deja de existir. No se puede deshacer.';

  @override
  String get deleteConfirm => 'Eliminar para siempre';

  @override
  String get deleteDone => 'Cuenta eliminada.';

  @override
  String settingsVersion(String version) {
    return 'versión $version';
  }

  @override
  String get exportSubject => 'Mis datos de Rotas';

  @override
  String get suggestExact => 'número confirmado';

  @override
  String get suggestApprox => 'número aproximado';

  @override
  String get suggestStreet => 'elígela y escribe el número';

  @override
  String runProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String runEndsAt(String time) {
    return 'fin $time';
  }

  @override
  String get runNextStop => 'Próxima parada';

  @override
  String get runEtaCaption => 'previsto';

  @override
  String get runNavigate => 'Navegar';

  @override
  String runNavigateIn(String app) {
    return 'en $app';
  }

  @override
  String get runNavigateFailed => 'No se pudo abrir la app de navegación.';

  @override
  String get runDelivered => 'Entregado';

  @override
  String get runNotDelivered => 'No entregado';

  @override
  String get runSkip => 'Saltar';

  @override
  String get runSkipped => 'Saltada';

  @override
  String get runReoptimize => 'Reoptimizar';

  @override
  String get runFinishDay => 'Terminar día';

  @override
  String runArrived(int meters) {
    return '¿Llegaste? Estás a $meters m.';
  }

  @override
  String get runMarkDelivered => 'Marcar entregado';

  @override
  String runPendingSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones esperando señal',
      one: '1 acción esperando señal',
    );
    return '$_temp0';
  }

  @override
  String get runUndo => 'Deshacer';

  @override
  String runDoneDelivered(int n) {
    return 'Parada $n entregada';
  }

  @override
  String runDoneFailed(int n) {
    return 'Parada $n: no entregada';
  }

  @override
  String runDoneSkipped(int n) {
    return 'Parada $n saltada';
  }

  @override
  String get reasonAbsent => 'Nadie atendió';

  @override
  String get reasonNotFound => 'Dirección no encontrada';

  @override
  String get reasonRefused => 'Rechazado';

  @override
  String get reasonOther => 'Otro motivo';

  @override
  String get runFinishTitle => '¿Terminar el día?';

  @override
  String runFinishBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paradas siguen pendientes y quedarán así.',
      one: '1 parada sigue pendiente y quedará así.',
      zero: 'Todas las paradas están hechas.',
    );
    return '$_temp0';
  }

  @override
  String get runFinishConfirm => 'Terminar';

  @override
  String get runReoptimizing => 'Reoptimizando lo que falta…';

  @override
  String get runReoptimizeOffline =>
      'Para reoptimizar se necesita señal. Tus entregas están guardadas.';

  @override
  String get runReoptimizeFailed =>
      'No se pudo reoptimizar ahora. Intenta de nuevo.';

  @override
  String get runNoLocation => 'No encontramos tu ubicación. Revisa el GPS.';

  @override
  String runCompleteBody(int delivered, int failed, int skipped) {
    return '$delivered entregadas · $failed no entregadas · $skipped saltadas';
  }

  @override
  String get runBackToRoutes => 'Volver a las rutas';

  @override
  String get runNoNext => 'No quedan paradas pendientes en el orden.';

  @override
  String get runStops => 'Paradas';

  @override
  String get runNotSaved =>
      'Esta ruta no está guardada en el teléfono. Conéctate a internet para abrirla.';

  @override
  String homeRunning(String name) {
    return 'En curso: $name';
  }

  @override
  String get homeContinue => 'Continuar';

  @override
  String get proofTitle => 'Comprobante';

  @override
  String get proofClose => 'Cerrar';

  @override
  String get proofTakePhoto => 'Tomar foto';

  @override
  String get proofPhotoHint => 'Opcional · puerta, paquete o quien recibió';

  @override
  String get proofRetake => 'Cambiar foto';

  @override
  String get proofRemovePhoto => 'Quitar';

  @override
  String get proofAddPhoto => 'Agregar foto';

  @override
  String get proofCameraFailed => 'No se pudo abrir la cámara.';

  @override
  String get proofNote => 'Observación';

  @override
  String get proofNoteHint => 'Ej.: dejado con el portero Jorge';

  @override
  String get proofNoteOptional => 'Observación (opcional)';

  @override
  String get proofWhatHappened => '¿Qué pasó?';

  @override
  String proofConfirmNext(int n) {
    return 'Confirmar e ir a la $n';
  }

  @override
  String proofRegisterNext(int n) {
    return 'Registrar e ir a la $n';
  }

  @override
  String get proofConfirmLast => 'Confirmar y terminar';

  @override
  String get proofRegisterLast => 'Registrar y terminar';

  @override
  String get proofSavedOffline =>
      'Guardado en el teléfono. Se sube cuando vuelva la señal.';

  @override
  String get settingsProofOnDelivery => 'Comprobante en la entrega';

  @override
  String get settingsProofOnDeliveryHint =>
      'Al tocar Entregado, abre foto y observación';

  @override
  String get summaryClosed => 'Día cerrado.';

  @override
  String summaryDeliveredOf(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'de $total paradas\nentregadas',
      one: 'de 1 parada\nentregada',
    );
    return '$_temp0';
  }

  @override
  String get summaryDistance => 'Distancia';

  @override
  String get summaryTime => 'Tiempo en la calle';

  @override
  String get summarySaved => 'menos que manejando en el orden de la lista';

  @override
  String get summaryNotDelivered => 'No entregadas';

  @override
  String get summaryNotVisited => 'No visitada';

  @override
  String get summaryDuplicate => 'Duplicar para mañana';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get paywallStopsLabel => 'paradas por ruta';

  @override
  String get paywallTitle => 'Una ruta del tamaño de tu día.';

  @override
  String paywallReasonStops(int limit) {
    return 'El plan gratis llega hasta $limit paradas por ruta.';
  }

  @override
  String get paywallReasonOptimizations =>
      'La optimización gratis de hoy ya se usó.';

  @override
  String paywallBenefitStops(int max) {
    return 'Hasta $max paradas por ruta';
  }

  @override
  String get paywallBenefitStopsHint =>
      'Las direcciones repetidas cuentan como una.';

  @override
  String get paywallBenefitOptimize => 'Optimiza cuantas veces necesites';

  @override
  String get paywallBenefitOptimizeHint =>
      '¿El cliente cambió el horario? Reoptimiza en plena ruta.';

  @override
  String paywallBenefitTrial(int days) {
    return '$days días gratis en tu día real';
  }

  @override
  String get paywallBenefitTrialHint => 'Pruébalo con tu ruta antes de pagar.';

  @override
  String get paywallPlanName => 'Pro mensual';

  @override
  String get paywallCancelAnytime => 'Cancela en la tienda cuando quieras';

  @override
  String get paywallPerMonth => 'por mes, después de la prueba';

  @override
  String paywallStartTrial(int days) {
    return 'Empezar $days días gratis';
  }

  @override
  String get paywallPrivacy => 'Privacidad';

  @override
  String get paywallTerms => 'Términos';

  @override
  String get paywallWelcome => '¡Listo! Eres Pro.';

  @override
  String get paywallNothingToRestore =>
      'No se encontró ninguna suscripción en esta cuenta.';

  @override
  String get paywallStoreError => 'La tienda no respondió. Intenta de nuevo.';

  @override
  String get paywallFakeNote => 'Compra simulada (desarrollo)';

  @override
  String routeStopsOfLimit(int count, int limit) {
    return '$count de $limit paradas';
  }

  @override
  String get settingsPlanPro => 'Pro';

  @override
  String settingsPlanProUntil(String date) {
    return 'Pro hasta $date';
  }

  @override
  String settingsPlanTrialUntil(String date) {
    return 'Prueba gratis hasta $date';
  }

  @override
  String get settingsSeePro => 'Ver Pro';

  @override
  String get deleteBodyPro =>
      'Tu suscripción Pro sigue activa en la tienda: cancélala en Google Play para que no te cobren.';

  @override
  String get errorPlanLimit => 'Tu plan no permite esto.';
}
