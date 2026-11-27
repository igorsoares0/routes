// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rotas';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonRetry => 'Try again';

  @override
  String packagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages',
      one: '1 package',
    );
    return '$_temp0';
  }

  @override
  String stopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
      zero: 'No stops',
    );
    return '$_temp0';
  }

  @override
  String stopLocating(String address) {
    return 'Locating $address…';
  }

  @override
  String get stopReviewHint => 'Approximate position · check';

  @override
  String get devComponentsTitle => 'Components';

  @override
  String get routesTitle => 'Routes';

  @override
  String get routesNew => 'New route';

  @override
  String get routesCreateFirst => 'Create first route';

  @override
  String get routesEmptyTitle => 'No routes here yet.';

  @override
  String get routesEmptyBody => 'Your first one takes less than a minute.';

  @override
  String get routesEmptyStep1Title => 'Add the addresses';

  @override
  String get routesEmptyStep1Body =>
      'Type them or paste the list from WhatsApp';

  @override
  String get routesEmptyStep2Title => 'Check the doubtful ones';

  @override
  String get routesEmptyStep2Body => 'Only the ones the app couldn\'t pin down';

  @override
  String get routesEmptyStep3Title => 'Optimize and go';

  @override
  String get routesEmptyStep3Body => 'Order and arrival times are ready';

  @override
  String get routesSectionAll => 'Your routes';

  @override
  String get routeNotOptimized => 'not optimized yet';

  @override
  String routeDefaultName(String date) {
    return 'Route for $date';
  }

  @override
  String get routeStatusDraft => 'Draft';

  @override
  String get routeStatusOptimizing => 'Optimizing';

  @override
  String get routeStatusOptimized => 'Optimized';

  @override
  String get routeStatusInProgress => 'In progress';

  @override
  String get routeStatusDone => 'Done';

  @override
  String get routeActionRename => 'Rename';

  @override
  String get routeActionDuplicate => 'Duplicate';

  @override
  String get routeActionDelete => 'Delete';

  @override
  String routeDeleteConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get routeDeleteConfirmBody =>
      'The route and its stops are removed from this device and the server.';

  @override
  String get routeRenameTitle => 'Route name';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonMoreActions => 'More actions';

  @override
  String get errorNetwork =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get routeAddAddressLabel => 'Add address';

  @override
  String get routeAddAddressHint => 'Street, number and district';

  @override
  String get routePasteList => 'Paste list';

  @override
  String get routeRename => 'Rename route';

  @override
  String get routeStopsHeader => 'Stops';

  @override
  String routeReviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses to check.',
      one: '1 address to check.',
    );
    return '$_temp0';
  }

  @override
  String get routeReviewBody => 'The pin may not be at the door.';

  @override
  String routeContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue with $count stops',
      one: 'Continue with 1 stop',
      zero: 'Add stops',
    );
    return '$_temp0';
  }

  @override
  String get routeEmptyStops =>
      'No stops yet. Type an address above or paste a list.';

  @override
  String get stopNotFound => 'Not found · check';

  @override
  String get pasteTitle => 'Paste list';

  @override
  String get pasteClear => 'Clear';

  @override
  String get pasteHelp =>
      'One address per line. Paste it from WhatsApp just as it came.';

  @override
  String get pasteFieldLabel => 'Address list';

  @override
  String get pasteHint => 'Paste the addresses here, one per line';

  @override
  String pasteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
      zero: 'No lines',
    );
    return '$_temp0';
  }

  @override
  String pasteAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count addresses',
      one: 'Add 1 address',
      zero: 'Add',
    );
    return '$_temp0';
  }

  @override
  String pasteResult(String lines, String stops) {
    return '$lines became $stops.';
  }

  @override
  String pasteResultGrouped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeated addresses were merged.',
      one: '1 repeated address was merged.',
    );
    return '$_temp0';
  }

  @override
  String get stopEditTitle => 'Edit stop';

  @override
  String get stopFieldAddress => 'Address';

  @override
  String get stopFieldComplements => 'Unit details (separate with commas)';

  @override
  String get stopFieldNotes => 'Note';

  @override
  String get stopFieldPackages => 'Packages';

  @override
  String get stopFieldWindow => 'Time window';

  @override
  String get stopWindowFrom => 'From';

  @override
  String get stopWindowTo => 'To';

  @override
  String get stopWindowNone => 'No window';

  @override
  String get stopFieldPriority => 'High priority';

  @override
  String get stopPriorityHint => 'Tries to fit this stop earlier in the route.';

  @override
  String stopUngroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split into $count stops',
    );
    return '$_temp0';
  }

  @override
  String get stopDelete => 'Delete stop';

  @override
  String get commonLess => 'Less';

  @override
  String get commonMore => 'More';

  @override
  String get errorRouteTooLarge => 'A route can have up to 250 stops.';

  @override
  String get errorInvalidState => 'This route can\'t be edited right now.';

  @override
  String get errorBudget =>
      'Couldn\'t locate addresses right now. Try again later.';

  @override
  String get errorValidation => 'Check the details and try again.';

  @override
  String get routeReviewAction => 'Review';

  @override
  String get reviewTitle => 'Checking';

  @override
  String get reviewClose => 'Close review';

  @override
  String get reviewDragHint => 'Drag the map to the door';

  @override
  String get reviewTagApprox => 'Approximate position';

  @override
  String get reviewTagNotFound => 'Not found';

  @override
  String get reviewWhyStreet =>
      'We found the street but not the number. Put the pin on the right door and it\'s saved for next time.';

  @override
  String get reviewWhyAmbiguous =>
      'There\'s a street with this name in more than one district. Check this is the right place.';

  @override
  String get reviewWhyNeighbor =>
      'We used a neighboring number. Check the pin is at the door.';

  @override
  String get reviewWhyApprox =>
      'The position may be off the door. Put the pin in the right place and it\'s saved for next time.';

  @override
  String get reviewWhyNotFound =>
      'We couldn\'t find this address. Drag the map to the door, or fix the address.';

  @override
  String get reviewConfirm => 'Looks right';

  @override
  String get reviewUseHere => 'Use this position';

  @override
  String get reviewEditAddress => 'Edit address';

  @override
  String get reviewRemove => 'Remove stop';

  @override
  String get reviewDone => 'All checked.';

  @override
  String get configTitle => 'Before you go';

  @override
  String get configStart => 'START';

  @override
  String get configStartNone => 'Choose start';

  @override
  String get configStartPrompt => 'Address you\'re leaving from';

  @override
  String get configEnd => 'FINISH';

  @override
  String get configEndNone => 'No finish';

  @override
  String get configEndReturn => 'Back to start';

  @override
  String get configEndOther => 'Another place';

  @override
  String get configEndPrompt => 'Finish address';

  @override
  String get configDeparture => 'Departure';

  @override
  String get configDepartureHint => 'Arrival times are counted from here';

  @override
  String get configNow => 'Now';

  @override
  String get configStops => 'stops';

  @override
  String get configPackages => 'packages';

  @override
  String get configWindows => 'with time window';

  @override
  String get configOptimize => 'Optimize route';

  @override
  String get configNeedStart => 'Choose a start to optimize.';

  @override
  String get configPlaceNotFound =>
      'We couldn\'t find that address. Check it and try again.';

  @override
  String get optimizingOverline => 'OPTIMIZING';

  @override
  String optimizingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finding the best order for $count stops.',
      one: 'Finding the best order for 1 stop.',
    );
    return '$_temp0';
  }

  @override
  String get optimizingStepAddresses => 'Addresses on the map';

  @override
  String get optimizingStepTimes => 'Time between stops';

  @override
  String get optimizingStepWindows => 'Fitting time windows…';

  @override
  String get optimizingHint =>
      'Takes a few seconds. You can keep the app open.';

  @override
  String get optimizingCancel => 'Cancel';

  @override
  String get optimizingDone => 'Done · see the route';

  @override
  String get optimizingFailed =>
      'Couldn\'t optimize right now. Try again in a moment.';

  @override
  String get optimizedTitle => 'Optimized route';

  @override
  String get optimizedDistance => 'distance';

  @override
  String get optimizedDuration => 'duration';

  @override
  String get optimizedEnd => 'finish';

  @override
  String optimizedSaved(String km) {
    return '−$km';
  }

  @override
  String optimizedOutTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops were left out.',
      one: '1 stop was left out.',
    );
    return '$_temp0';
  }

  @override
  String get optimizedOutBody => 'See why and fix it.';

  @override
  String get optimizedOutAction => 'See';

  @override
  String get optimizedStale => 'The route changed after optimizing.';

  @override
  String get optimizedStaleBody => 'Re-optimize to update the order and times.';

  @override
  String get optimizedReoptimize => 'Re-optimize';

  @override
  String get optimizedReorder => 'Reorder by hand';

  @override
  String get optimizedEditStops => 'Edit stops';

  @override
  String get optimizedStart => 'Start route';

  @override
  String get optimizedFrom => 'Start';

  @override
  String get optimizedBackToStart => 'Back to start';

  @override
  String get optimizedArrival => 'Finish';

  @override
  String get outTitle => 'Left out';

  @override
  String outIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops didn\'t fit. Fix them and re-optimize.',
      one: '1 stop didn\'t fit. Fix it and re-optimize.',
    );
    return '$_temp0';
  }

  @override
  String outWindow(String window) {
    return 'Window $window, but the route passes there outside that time.';
  }

  @override
  String get outNoPin =>
      'No position on the map yet. Place the pin and it joins the route.';

  @override
  String get outUnreachable =>
      'We couldn\'t find a driving path here. Check the pin.';

  @override
  String get outChangeTime => 'Change time';

  @override
  String get outRemoveWindow => 'Remove window';

  @override
  String get outRemove => 'Remove from route';

  @override
  String get outPlacePin => 'Place the pin';

  @override
  String get outContinue => 'Continue without them';

  @override
  String get reorderTitle => 'Reorder';

  @override
  String get reorderHint => 'Drag to change the order. Times are recalculated.';

  @override
  String get reorderSave => 'Save order';

  @override
  String get permTitle => 'Your location, only while the app is open.';

  @override
  String get permBenefit1 => 'Route start without typing anything';

  @override
  String get permBenefit2 => 'You on the map during deliveries';

  @override
  String get permBenefit3 => 'A heads-up when you reach the stop';

  @override
  String get permPrivacy =>
      'Your position never leaves your phone. Nobody tracks you.';

  @override
  String get permAllow => 'Allow location';

  @override
  String get permNotNow => 'Not now';

  @override
  String get permDeniedForever =>
      'Location is blocked for Rotas. Allow it in your phone settings.';

  @override
  String get permServiceOff => 'Your phone\'s location is turned off.';

  @override
  String get permOpenSettings => 'Open settings';

  @override
  String get permNoFix =>
      'Couldn\'t get your position right now. Try again or type the address.';

  @override
  String get configUseLocation => 'Use my location';

  @override
  String get configTypeAddress => 'Type an address';

  @override
  String get configMyLocation => 'My location';

  @override
  String get configLocating => 'Getting your position…';

  @override
  String get loginTitle => 'Your route for the day, in the right order.';

  @override
  String get loginBody => 'Paste the list, optimize and start delivering.';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginApple => 'Continue with Apple';

  @override
  String get loginEmail => 'Sign in with email';

  @override
  String get loginTermsPrefix => 'By continuing, you accept the ';

  @override
  String get loginTerms => 'Terms of use';

  @override
  String get loginTermsAnd => ' and the ';

  @override
  String get loginPrivacy => 'Privacy policy';

  @override
  String get languageName => 'English';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get languagePick => 'Language';

  @override
  String get emailTitleSignIn => 'Sign in with email';

  @override
  String get emailTitleSignUp => 'Create account';

  @override
  String get emailField => 'Email';

  @override
  String get passwordField => 'Password';

  @override
  String get passwordHint => 'At least 6 characters';

  @override
  String get emailSignIn => 'Sign in';

  @override
  String get emailSignUp => 'Create account';

  @override
  String get emailToSignUp => 'No account? Create one';

  @override
  String get emailToSignIn => 'Already have an account? Sign in';

  @override
  String get emailForgot => 'Forgot password';

  @override
  String get emailResetSent =>
      'If this email has an account, we sent a link to set a new password.';

  @override
  String get authErrorInvalid => 'Wrong email or password.';

  @override
  String get authErrorEmailInUse =>
      'There\'s already an account with this email. Sign in instead.';

  @override
  String get authErrorWeak => 'Weak password: use at least 6 characters.';

  @override
  String get authErrorEmail => 'This email doesn\'t look valid.';

  @override
  String get authErrorTooMany =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authErrorNetwork => 'No connection. Check your internet.';

  @override
  String get authErrorUnknown =>
      'Couldn\'t sign in right now. Please try again.';

  @override
  String get accountMenu => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPlanFree => 'Free';

  @override
  String get settingsOnStreet => 'ON THE STREET';

  @override
  String get settingsNavApp => 'Navigation app';

  @override
  String get settingsServiceTime => 'Time at each stop';

  @override
  String get settingsDistance => 'Distance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get navAuto => 'Automatic';

  @override
  String get navWaze => 'Waze';

  @override
  String get navGoogle => 'Google Maps';

  @override
  String get navApple => 'Apple Maps';

  @override
  String get unitsKm => 'Kilometers';

  @override
  String get unitsMi => 'Miles';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get serviceTimeHint => 'Applies to stops you add from now on.';

  @override
  String get settingsSubscription => 'SUBSCRIPTION';

  @override
  String get settingsPlanFreeRow => 'Free plan';

  @override
  String get settingsRestore => 'Restore purchases';

  @override
  String get settingsYourData => 'YOUR DATA';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExportFormat => 'JSON';

  @override
  String get settingsDelete => 'Delete account';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteBody =>
      'Your routes and stops are erased right away and the account stops existing. This can\'t be undone.';

  @override
  String get deleteConfirm => 'Delete forever';

  @override
  String get deleteDone => 'Account deleted.';

  @override
  String settingsVersion(String version) {
    return 'version $version';
  }

  @override
  String get exportSubject => 'My Rotas data';

  @override
  String get suggestExact => 'number confirmed';

  @override
  String get suggestApprox => 'approximate number';

  @override
  String get suggestStreet => 'pick it and type the number';

  @override
  String runProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String runEndsAt(String time) {
    return 'ends $time';
  }

  @override
  String get runNextStop => 'Next stop';

  @override
  String get runEtaCaption => 'expected';

  @override
  String get runNavigate => 'Navigate';

  @override
  String runNavigateIn(String app) {
    return 'in $app';
  }

  @override
  String get runNavigateFailed => 'Couldn\'t open the navigation app.';

  @override
  String get runDelivered => 'Delivered';

  @override
  String get runNotDelivered => 'Not delivered';

  @override
  String get runSkip => 'Skip';

  @override
  String get runSkipped => 'Skipped';

  @override
  String get runReoptimize => 'Re-optimize';

  @override
  String get runFinishDay => 'End day';

  @override
  String runArrived(int meters) {
    return 'Arrived? You\'re $meters m away.';
  }

  @override
  String get runMarkDelivered => 'Mark delivered';

  @override
  String runPendingSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions waiting for signal',
      one: '1 action waiting for signal',
    );
    return '$_temp0';
  }

  @override
  String get runUndo => 'Undo';

  @override
  String runDoneDelivered(int n) {
    return 'Stop $n delivered';
  }

  @override
  String runDoneFailed(int n) {
    return 'Stop $n: not delivered';
  }

  @override
  String runDoneSkipped(int n) {
    return 'Stop $n skipped';
  }

  @override
  String get reasonAbsent => 'Nobody answered';

  @override
  String get reasonNotFound => 'Address not found';

  @override
  String get reasonRefused => 'Refused';

  @override
  String get reasonOther => 'Other reason';

  @override
  String get runFinishTitle => 'End the day?';

  @override
  String runFinishBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops are still pending and will stay that way.',
      one: '1 stop is still pending and will stay that way.',
      zero: 'All stops are done.',
    );
    return '$_temp0';
  }

  @override
  String get runFinishConfirm => 'End';

  @override
  String get runReoptimizing => 'Re-optimizing what\'s left…';

  @override
  String get runReoptimizeOffline =>
      'Re-optimizing needs a signal. Your deliveries are saved.';

  @override
  String get runReoptimizeFailed => 'Couldn\'t re-optimize now. Try again.';

  @override
  String get runNoLocation => 'We couldn\'t find your location. Check the GPS.';

  @override
  String runCompleteBody(int delivered, int failed, int skipped) {
    return '$delivered delivered · $failed not delivered · $skipped skipped';
  }

  @override
  String get runBackToRoutes => 'Back to routes';

  @override
  String get runNoNext => 'No pending stops left in the order.';

  @override
  String get runStops => 'Stops';

  @override
  String get runNotSaved =>
      'This route isn\'t saved on the phone. Connect to the internet to open it.';

  @override
  String homeRunning(String name) {
    return 'In progress: $name';
  }

  @override
  String get homeContinue => 'Continue';

  @override
  String get proofTitle => 'Proof of delivery';

  @override
  String get proofClose => 'Close';

  @override
  String get proofTakePhoto => 'Take photo';

  @override
  String get proofPhotoHint => 'Optional · door, package or who received it';

  @override
  String get proofRetake => 'Retake';

  @override
  String get proofRemovePhoto => 'Remove';

  @override
  String get proofAddPhoto => 'Add photo';

  @override
  String get proofCameraFailed => 'Couldn\'t open the camera.';

  @override
  String get proofNote => 'Note';

  @override
  String get proofNoteHint => 'E.g. left with the doorman';

  @override
  String get proofNoteOptional => 'Note (optional)';

  @override
  String get proofWhatHappened => 'What happened?';

  @override
  String proofConfirmNext(int n) {
    return 'Confirm and go to $n';
  }

  @override
  String proofRegisterNext(int n) {
    return 'Save and go to $n';
  }

  @override
  String get proofConfirmLast => 'Confirm and finish';

  @override
  String get proofRegisterLast => 'Save and finish';

  @override
  String get proofSavedOffline =>
      'Saved on the phone. Uploads when the signal is back.';

  @override
  String get settingsProofOnDelivery => 'Proof on delivery';

  @override
  String get settingsProofOnDeliveryHint =>
      'Tapping Delivered opens photo and note';

  @override
  String get summaryClosed => 'Day closed.';

  @override
  String summaryDeliveredOf(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'of $total stops\ndelivered',
      one: 'of 1 stop\ndelivered',
    );
    return '$_temp0';
  }

  @override
  String get summaryDistance => 'Distance';

  @override
  String get summaryTime => 'Time on the road';

  @override
  String get summarySaved => 'less than driving in list order';

  @override
  String get summaryNotDelivered => 'Not delivered';

  @override
  String get summaryNotVisited => 'Not visited';

  @override
  String get summaryDuplicate => 'Duplicate for tomorrow';

  @override
  String get commonClose => 'Close';

  @override
  String get paywallStopsLabel => 'stops per route';

  @override
  String get paywallTitle => 'A route as big as your day.';

  @override
  String paywallReasonStops(int limit) {
    return 'The free plan allows up to $limit stops per route.';
  }

  @override
  String get paywallReasonOptimizations =>
      'Today\'s free optimization has been used.';

  @override
  String paywallBenefitStops(int max) {
    return 'Up to $max stops per route';
  }

  @override
  String get paywallBenefitStopsHint => 'Repeated addresses count as one.';

  @override
  String get paywallBenefitOptimize => 'Optimize as often as you need';

  @override
  String get paywallBenefitOptimizeHint =>
      'Customer changed the time? Re-optimize mid-route.';

  @override
  String paywallBenefitTrial(int days) {
    return '$days free days on your real day';
  }

  @override
  String get paywallBenefitTrialHint =>
      'Try it with your own route before paying.';

  @override
  String get paywallPlanName => 'Pro monthly';

  @override
  String get paywallCancelAnytime => 'Cancel in the store anytime';

  @override
  String get paywallPerMonth => 'per month, after the trial';

  @override
  String paywallStartTrial(int days) {
    return 'Start $days free days';
  }

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallWelcome => 'Done! You\'re Pro.';

  @override
  String get paywallNothingToRestore =>
      'No subscription found on this account.';

  @override
  String get paywallStoreError => 'The store didn\'t respond. Try again.';

  @override
  String get paywallFakeNote => 'Simulated purchase (development)';

  @override
  String routeStopsOfLimit(int count, int limit) {
    return '$count of $limit stops';
  }

  @override
  String get settingsPlanPro => 'Pro';

  @override
  String settingsPlanProUntil(String date) {
    return 'Pro until $date';
  }

  @override
  String settingsPlanTrialUntil(String date) {
    return 'Free trial until $date';
  }

  @override
  String get settingsSeePro => 'See Pro';

  @override
  String get deleteBodyPro =>
      'Your Pro subscription stays active in the store: cancel it in Google Play to avoid being charged.';

  @override
  String get errorPlanLimit => 'Your plan doesn\'t allow this.';
}
