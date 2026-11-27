import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_service.dart';
import '../data/routes_repository.dart';
import '../domain/route_summary.dart';

/// Estado da tela "Minhas rotas".
class RoutesController extends AsyncNotifier<List<RouteSummary>> {
  RoutesRepository get _repo => ref.read(routesRepositoryProvider);

  @override
  Future<List<RouteSummary>> build() {
    ref.watch(authStateProvider); // outro usuário = outra lista
    return ref.watch(routesRepositoryProvider).list();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_repo.list);
  }

  /// Cria e devolve o id; a lista recarrega em seguida.
  Future<String> create(String name) async {
    final id = await _repo.create(name);
    ref.invalidateSelf();
    return id;
  }

  Future<void> rename(String id, String name) async {
    await _repo.rename(id, name);
    await refresh();
  }

  Future<String> duplicate(String id) async {
    final copy = await _repo.duplicate(id);
    await refresh();
    return copy;
  }

  /// Some da lista na hora; volta se o servidor recusar.
  Future<void> delete(String id) async {
    final before = state.value ?? [];
    state = AsyncData([
      for (final r in before)
        if (r.id != id) r,
    ]);
    try {
      await _repo.delete(id);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final routesControllerProvider =
    AsyncNotifierProvider<RoutesController, List<RouteSummary>>(
      RoutesController.new,
    );
