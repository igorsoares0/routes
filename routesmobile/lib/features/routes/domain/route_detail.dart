import 'package:freezed_annotation/freezed_annotation.dart';

import 'route_summary.dart';

part 'route_detail.freezed.dart';
part 'route_detail.g.dart';

@freezed
abstract class LonLat with _$LonLat {
  const factory LonLat({required double lon, required double lat}) = _LonLat;

  factory LonLat.fromJson(Map<String, dynamic> json) => _$LonLatFromJson(json);
}

/// Parada (StopOut da API, doc §14).
@freezed
abstract class Stop with _$Stop {
  const Stop._();

  const factory Stop({
    required String id,
    required String rawAddress,
    @Default([]) List<String> complements,
    @Default(1) int packageCount,
    LonLat? location,
    String? geocodeSource,
    double? geocodeConfidence,
    String? label,
    String? district,
    @Default(false) bool needsReview,
    String? timeWindowStart, // "HH:MM:SS"
    String? timeWindowEnd,
    @Default(60) int serviceTimeS,
    @Default(0) int priority,
    int? sequence,
    String? eta, // ISO 8601 no fuso da rota: "2026-11-25T08:12:00-03:00"
    @Default('pending') String status, // pending | delivered | failed | skipped
    String? failureReason, // absent | not_found | refused | other
    @Default(false) bool hasPhoto,
    String? proofNote, // observação do motorista ao concluir
    String? notes, // recado do cliente ("Interfone 52")
    String? completedAt, // ISO 8601 no fuso da rota
  }) = _Stop;

  factory Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);

  /// O que aparece como título: o endereço encontrado, senão o que foi digitado.
  String get title => label ?? rawAddress;

  bool get hasWindow => timeWindowStart != null || timeWindowEnd != null;

  bool get isPending => status == 'pending';
}

@freezed
abstract class Leg with _$Leg {
  const factory Leg({
    required int idx,
    String? fromStopId,
    String? toStopId,
    required String polyline6,
    required int distanceM,
    required int durationS,
  }) = _Leg;

  factory Leg.fromJson(Map<String, dynamic> json) => _$LegFromJson(json);
}

@freezed
abstract class Unassigned with _$Unassigned {
  const factory Unassigned({required String stopId, required String reason}) =
      _Unassigned;

  factory Unassigned.fromJson(Map<String, dynamic> json) =>
      _$UnassignedFromJson(json);
}

/// Rota completa (GET /v1/routes/{id}).
@freezed
abstract class RouteDetail with _$RouteDetail {
  const RouteDetail._();

  const factory RouteDetail({
    required String id,
    required String name,
    required String status,
    String? timezone,
    String? departureAt, // ISO 8601 no fuso da rota
    LonLat? start,
    String? startAddress,
    @Default('none') String endMode,
    LonLat? end,
    String? endAddress,
    int? totalDistanceM,
    int? totalDurationS,
    int? originalDistanceM,
    @Default(0) int currentLeg,
    String? startedAt, // ISO 8601 no fuso da rota
    String? finishedAt,
    @Default([]) List<Stop> stops,
    @Default([]) List<Leg> legs,
    @Default([]) List<Unassigned> unassigned,
  }) = _RouteDetail;

  factory RouteDetail.fromJson(Map<String, dynamic> json) =>
      _$RouteDetailFromJson(json);

  RouteStatus get routeStatus =>
      RouteSummary(
            id: id,
            name: name,
            status: status,
            stopCount: 0,
            createdAt: DateTime(0),
          ) // fmt: skip
          .routeStatus;

  bool get isOptimized => status == 'optimized';
  bool get isRunning => status == 'in_progress';
  bool get isDone => status == 'done';

  /// Próxima parada da execução: a primeira pendente na ordem.
  Stop? get nextStop => ordered.where((s) => s.isPending).firstOrNull;

  /// Paradas na ordem otimizada (as que entraram na rota).
  List<Stop> get ordered => [
    for (final s in stops)
      if (s.sequence != null) s,
  ]..sort((a, b) => a.sequence!.compareTo(b.sequence!));

  /// Fora da rota: não couberam (janela) ou ainda sem posição no mapa.
  List<Stop> get outOfRoute => [
    for (final s in stops)
      if (s.sequence == null && (s.location == null || isOptimized)) s,
  ];

  String? unassignedReason(String stopId) =>
      unassigned.where((u) => u.stopId == stopId).firstOrNull?.reason;

  int get savedMeters => (originalDistanceM ?? 0) - (totalDistanceM ?? 0) > 0
      ? originalDistanceM! - totalDistanceM!
      : 0;

  int get reviewCount =>
      stops.where((s) => s.needsReview || s.location == null).length;
  int get packageCount => stops.fold(0, (sum, s) => sum + s.packageCount);
}

/// Resumo de "colar lista": quantas linhas viraram quantas paradas.
@freezed
abstract class AddSummary with _$AddSummary {
  const factory AddSummary({
    required int entries,
    required int stops,
    required int grouped,
  }) = _AddSummary;

  factory AddSummary.fromJson(Map<String, dynamic> json) =>
      _$AddSummaryFromJson(json);
}
