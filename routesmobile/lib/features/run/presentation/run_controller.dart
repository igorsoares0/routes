import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_service.dart';
import '../../paywall/presentation/plan_limit.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/routes_controller.dart';
import '../data/run_repository.dart';
import '../data/sync_service.dart';

/// A rota em execução como está no celular (atualiza a cada ação e sincronização).
final runRouteProvider = StreamProvider.autoDispose
    .family<RouteDetail?, String>(
      (ref, id) => ref.watch(runRepositoryProvider).watch(id),
    );

/// Ações esperando sinal (selo de nuvem riscada no topo da execução).
final pendingSyncProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(runRepositoryProvider).pendingCount(),
);

/// Posição do motorista enquanto a execução está aberta (RF-47).
final runPositionProvider = StreamProvider.autoDispose<LonLat>(
  (ref) => ref.watch(locationServiceProvider).positions(),
);

/// Rotas em andamento guardadas no celular: abrem mesmo sem sinal.
final localRunningProvider = FutureProvider.autoDispose<List<RouteDetail>>(
  (ref) => ref.watch(runRepositoryProvider).running(),
);

enum ReoptimizeResult { done, offline, failed, planLimit }

/// Ações da tela de execução.
class RunActions {
  RunActions(this.ref);
  final Ref ref;

  RunRepository get _run => ref.read(runRepositoryProvider);

  /// "Iniciar rota": guarda no celular e marca como iniciada (a fila envia depois).
  Future<void> start(String routeId) async {
    await _run.download(routeId);
    await _run.start(routeId);
    ref.invalidate(routesControllerProvider);
    ref.invalidate(localRunningProvider);
  }

  Future<void> complete(
    String routeId,
    String stopId,
    String status, {
    String? failureReason,
    String? notes,
    String? photoPath,
  }) => _run.complete(
    routeId,
    stopId,
    status: status,
    failureReason: failureReason,
    notes: notes,
    photoPath: photoPath,
  );

  Future<void> finish(String routeId) async {
    await _run.finish(routeId);
    ref.invalidate(routesControllerProvider);
    ref.invalidate(localRunningProvider);
  }

  /// Reotimizar o que falta a partir de [from]. Precisa de sinal: antes, tudo o que foi
  /// feito precisa ter chegado ao servidor (senão ele reordenaria paradas já entregues).
  Future<ReoptimizeResult> reoptimize(String routeId, LonLat from) async {
    final synced = await ref.read(syncServiceProvider).syncNow();
    if (!synced) return ReoptimizeResult.offline;
    try {
      final repo = ref.read(routeRepositoryProvider);
      final job = await repo.optimize(routeId, from: from);
      await repo.waitForJob(job);
      await _run.download(routeId);
      return ReoptimizeResult.done;
    } catch (e) {
      // Grátis: a otimização do dia já foi usada (doc: reotimizar conta)
      return isPlanLimit(e)
          ? ReoptimizeResult.planLimit
          : ReoptimizeResult.failed;
    }
  }
}

final runActionsProvider = Provider<RunActions>(RunActions.new);
