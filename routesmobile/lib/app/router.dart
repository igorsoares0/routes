import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/prefs.dart';
import '../features/location/presentation/permission_screen.dart';

import '../features/dev/components_screen.dart';
import '../features/optimize/presentation/configure_screen.dart';
import '../features/optimize/presentation/optimized_screen.dart';
import '../features/optimize/presentation/optimizing_screen.dart';
import '../features/optimize/presentation/out_of_route_screen.dart';
import '../features/optimize/presentation/reorder_screen.dart';
import '../features/review/presentation/review_screen.dart';
import '../features/routes/presentation/route_screen.dart';
import '../features/routes/presentation/routes_screen.dart';
import '../features/stops/presentation/paste_stops_screen.dart';

/// Rotas de navegação do app (fluxo do design: docs/design/README.md).
final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(prefsProvider);
  return GoRouter(
    // Primeira abertura: explica a localização antes de "Minhas rotas" (fluxo do design).
    redirect: (_, state) =>
        state.matchedLocation == '/' &&
            !(prefs.getBool(permissionIntroShownKey) ?? false)
        ? '/location-permission'
        : null,
    routes: [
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
