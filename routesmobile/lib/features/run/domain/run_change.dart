import '../../routes/domain/route_detail.dart';

/// Uma ação do motorista durante a rota, como fica na fila e vai para /v1/sync.
class RunChange {
  const RunChange({
    required this.id,
    required this.type,
    required this.routeId,
    required this.at,
    this.stopId,
    this.data = const {},
    this.photoPath,
    this.photoKey,
  });

  static const start = 'route.start';
  static const complete = 'stop.complete';
  static const finish = 'route.finish';

  final String id;
  final String type;
  final String routeId;
  final String? stopId;
  final Map<String, dynamic> data;
  final DateTime at; // quando o motorista tocou
  final String? photoPath;
  final String? photoKey;

  bool get waitsForPhoto => photoPath != null && photoKey == null;

  /// Formato de /v1/sync (doc §14).
  Map<String, dynamic> toSync() => {
    'id': id,
    'type': type,
    if (type == complete) 'stop_id': stopId else 'route_id': routeId,
    'data': {...data, 'photo_key': ?photoKey},
    'client_updated_at': at.toUtc().toIso8601String(),
  };
}

/// Aplica as mudanças ainda não enviadas sobre a versão do servidor, com as mesmas regras
/// dele (ADR-022). Assim a tela mostra na hora o que o motorista fez, com ou sem sinal.
RouteDetail applyChanges(RouteDetail route, Iterable<RunChange> changes) {
  var r = route;
  for (final c in changes) {
    if (c.routeId != r.id) continue;
    switch (c.type) {
      case RunChange.start:
        r = _start(r, c.at);
      case RunChange.finish:
        if (r.startedAt != null && !r.isDone) r = _finish(r, c.at);
      case RunChange.complete:
        r = _complete(r, c);
    }
  }
  return r;
}

RouteDetail _start(RouteDetail r, DateTime at) {
  if (r.isRunning) return r;
  if (r.isDone) return r.copyWith(status: 'in_progress', finishedAt: null);
  return r.copyWith(
    status: 'in_progress',
    startedAt: r.startedAt ?? isoLocal(at),
  );
}

RouteDetail _finish(RouteDetail r, DateTime at) => r.copyWith(
  status: 'done',
  finishedAt: isoLocal(at),
  currentLeg: nextLeg(r),
);

RouteDetail _complete(RouteDetail r, RunChange c) {
  final i = r.stops.indexWhere((s) => s.id == c.stopId);
  if (i < 0) return r;
  final status = c.data['status'] as String;
  if (r.startedAt == null) {
    r = _start(r, c.at);
  } else if (r.isDone && status == 'pending') {
    r = r.copyWith(status: 'in_progress', finishedAt: null);
  }
  final pending = status == 'pending';
  final stop = r.stops[i].copyWith(
    status: status,
    failureReason: status == 'failed'
        ? c.data['failure_reason'] as String?
        : null,
    proofNote: pending ? null : c.data['notes'] as String?,
    completedAt: pending ? null : isoLocal(c.at),
    hasPhoto: !pending && (c.photoPath != null || c.photoKey != null),
  );
  r = r.copyWith(stops: [...r.stops]..[i] = stop);
  if (!r.isRunning) return r;
  final left = r.stops.where((s) => s.sequence != null && s.isPending);
  return left.isEmpty ? _finish(r, c.at) : r.copyWith(currentLeg: nextLeg(r));
}

/// Trecho que leva à próxima parada pendente (como routes.current_leg no servidor).
int nextLeg(RouteDetail r) {
  final pending = {
    for (final s in r.stops)
      if (s.isPending) s.id,
  };
  final legs = [...r.legs]..sort((a, b) => a.idx.compareTo(b.idx));
  for (final leg in legs) {
    if (pending.contains(leg.toStopId)) return leg.idx;
  }
  return legs.isEmpty ? 0 : legs.last.idx;
}

/// "2026-11-25T09:02:00-03:00": horário do celular com o fuso, como a API devolve.
String isoLocal(DateTime t) {
  final l = t.toLocal();
  final off = l.timeZoneOffset;
  final sign = off.isNegative ? '-' : '+';
  String two(int n) => n.abs().toString().padLeft(2, '0');
  final base = l.toIso8601String().split('.').first;
  return '$base$sign${two(off.inHours)}:${two(off.inMinutes % 60)}';
}
