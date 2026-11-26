import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../address/data/suggest_repository.dart';
import '../data/route_repository.dart';
import '../domain/route_detail.dart';
import 'routes_controller.dart';

/// Estado de uma rota aberta (tela "Nova rota / paradas").
class RouteController extends AsyncNotifier<RouteDetail> {
  RouteController(this.routeId);

  final String routeId;

  RouteRepository get _repo => ref.read(routeRepositoryProvider);

  @override
  Future<RouteDetail> build() =>
      ref.watch(routeRepositoryProvider).get(routeId);

  Future<void> reload() async {
    state = await AsyncValue.guard(() => _repo.get(routeId));
    // A lista "Minhas rotas" mostra contagem e status: atualiza também.
    ref.invalidate(routesControllerProvider);
  }

  Future<AddSummary> addAddresses(List<String> addresses) async {
    try {
      return await _repo.addStops(routeId, addresses);
    } finally {
      await reload();
    }
  }

  Future<void> addPicked(AddressSuggestion s) async {
    try {
      await _repo.addPicked(routeId, s);
    } finally {
      await reload();
    }
  }

  Future<void> rename(String name) async {
    await _repo.rename(routeId, name);
    await reload();
  }

  /// Partida, chegada e horário de saída.
  Future<void> updateRoute(Map<String, dynamic> body) async {
    state = AsyncData(await _repo.patch(routeId, body));
    ref.invalidate(routesControllerProvider);
  }

  Future<void> setOrder(List<String> stopIds) async {
    state = AsyncData(await _repo.setOrder(routeId, stopIds));
    ref.invalidate(routesControllerProvider);
  }

  Future<void> updateStop(String stopId, Map<String, dynamic> body) async {
    await _repo.patchStop(stopId, body);
    await reload();
  }

  Future<void> ungroup(String stopId) async {
    await _repo.ungroup(stopId);
    await reload();
  }

  /// Some da lista na hora; volta se o servidor recusar.
  Future<void> deleteStop(String stopId) async {
    final before = state.value;
    if (before != null) {
      state = AsyncData(
        before.copyWith(
          stops: [
            for (final s in before.stops)
              if (s.id != stopId) s,
          ],
        ),
      );
    }
    try {
      await _repo.deleteStop(stopId);
      await reload();
    } catch (_) {
      if (before != null) state = AsyncData(before);
      rethrow;
    }
  }
}

final routeControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RouteController, RouteDetail, String>(RouteController.new);
