import 'package:freezed_annotation/freezed_annotation.dart';

part 'route_summary.freezed.dart';
part 'route_summary.g.dart';

enum RouteStatus { draft, optimizing, optimized, inProgress, done }

/// Item da lista "Minhas rotas" (GET /v1/routes).
@freezed
abstract class RouteSummary with _$RouteSummary {
  const RouteSummary._();

  const factory RouteSummary({
    required String id,
    required String name,
    required String status,
    DateTime? departureAt,
    required int stopCount,
    int? totalDistanceM,
    required DateTime createdAt,
  }) = _RouteSummary;

  factory RouteSummary.fromJson(Map<String, dynamic> json) =>
      _$RouteSummaryFromJson(json);

  RouteStatus get routeStatus => switch (status) {
    'optimizing' => RouteStatus.optimizing,
    'optimized' => RouteStatus.optimized,
    'in_progress' => RouteStatus.inProgress,
    'done' => RouteStatus.done,
    _ => RouteStatus.draft,
  };

  /// Data que aparece na lista: a saída, se marcada; senão a criação.
  DateTime get displayDate => (departureAt ?? createdAt).toLocal();
}
