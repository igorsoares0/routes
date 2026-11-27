import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/auth_service.dart';
import '../core/prefs.dart';
import '../features/auth/presentation/email_login_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/location/presentation/permission_screen.dart';

import '../features/dev/components_screen.dart';
import '../features/optimize/presentation/configure_screen.dart';
import '../features/optimize/presentation/optimized_screen.dart';
import '../features/optimize/presentation/optimizing_screen.dart';
import '../features/optimize/presentation/out_of_route_screen.dart';
import '../features/optimize/presentation/reorder_screen.dart';
import '../features/review/presentation/review_screen.dart';
import '../features/routes/presentation/route_screen.dart';
import '../features/paywall/presentation/paywall_screen.dart';
import '../features/routes/presentation/routes_screen.dart';
import '../features/run/presentation/proof_screen.dart';
import '../features/run/presentation/run_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/stops/presentation/paste_stops_screen.dart';

/// Avisa o roteador quando alguém entra ou sai.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<AuthUser?> changes) {
    _sub = changes.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthUser?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Rotas de navegação do app (fluxo do design: Login → Permissão → Minhas rotas → …).
final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(prefsProvider);
  final auth = ref.watch(authServiceProvider);
  final refresh = _AuthRefresh(auth.changes);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    refreshListenable: refresh,
    redirect: (_, state) {
      final atLogin = state.matchedLocation.startsWith('/login');
      if (auth.current == null) return atLogin ? null : '/login';
      if (atLogin) return '/';
      // Primeira abertura: explica a localização antes de "Minhas rotas".
      if (state.matchedLocation == '/' &&
          !(prefs.getBool(permissionIntroShownKey) ?? false)) {
        return '/location-permission';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/paywall',
        builder: (_, state) =>
            PaywallScreen(reason: state.uri.queryParameters['reason']),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
        routes: [
          GoRoute(path: 'email', builder: (_, _) => const EmailLoginScreen()),
        ],
      ),
      GoRoute(
        path: '/location-permission',
        builder: (_, _) => const PermissionScreen(),
      ),
      GoRoute(path: '/', builder: (_, _) => const RoutesScreen()),
      GoRoute(
        path: '/routes/:id',
        builder: (_, state) =>
            RouteScreen(routeId: state.pathParameters['id']!),
        routes: [
          GoRoute(path: 'paste', builder: (_, _) => const PasteStopsScreen()),
          GoRoute(
            path: 'review',
            builder: (_, state) =>
                ReviewScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'configure',
            builder: (_, state) =>
                ConfigureScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'optimizing',
            builder: (_, state) => OptimizingScreen(
              routeId: state.pathParameters['id']!,
              jobId: int.parse(state.uri.queryParameters['job']!),
            ),
          ),
          GoRoute(
            path: 'optimized',
            builder: (_, state) =>
                OptimizedScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'out',
            builder: (_, state) =>
                OutOfRouteScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'reorder',
            builder: (_, state) =>
                ReorderScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'run',
            builder: (_, state) =>
                RunScreen(routeId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'proof/:stopId',
                builder: (_, state) => ProofScreen(
                  routeId: state.pathParameters['id']!,
                  stopId: state.pathParameters['stopId']!,
                  failed: state.uri.queryParameters['failed'] == '1',
                ),
              ),
            ],
          ),
        ],
      ),
      if (kDebugMode) ...[
        GoRoute(
          path: '/dev/components',
          builder: (_, _) => const ComponentsScreen(),
        ),
      ],
    ],
  );
});
