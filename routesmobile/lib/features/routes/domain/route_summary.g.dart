// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RouteSummary _$RouteSummaryFromJson(Map<String, dynamic> json) =>
    _RouteSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      departureAt: json['departure_at'] == null
          ? null
          : DateTime.parse(json['departure_at'] as String),
      stopCount: (json['stop_count'] as num).toInt(),
      totalDistanceM: (json['total_distance_m'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$RouteSummaryToJson(_RouteSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'departure_at': instance.departureAt?.toIso8601String(),
      'stop_count': instance.stopCount,
      'total_distance_m': instance.totalDistanceM,
      'created_at': instance.createdAt.toIso8601String(),
    };
