// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LonLat _$LonLatFromJson(Map<String, dynamic> json) => _LonLat(
  lon: (json['lon'] as num).toDouble(),
  lat: (json['lat'] as num).toDouble(),
);

Map<String, dynamic> _$LonLatToJson(_LonLat instance) => <String, dynamic>{
  'lon': instance.lon,
  'lat': instance.lat,
};

_Stop _$StopFromJson(Map<String, dynamic> json) => _Stop(
  id: json['id'] as String,
  rawAddress: json['raw_address'] as String,
  complements:
      (json['complements'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  packageCount: (json['package_count'] as num?)?.toInt() ?? 1,
  location: json['location'] == null
      ? null
      : LonLat.fromJson(json['location'] as Map<String, dynamic>),
  geocodeSource: json['geocode_source'] as String?,
  geocodeConfidence: (json['geocode_confidence'] as num?)?.toDouble(),
  label: json['label'] as String?,
  district: json['district'] as String?,
  needsReview: json['needs_review'] as bool? ?? false,
  timeWindowStart: json['time_window_start'] as String?,
  timeWindowEnd: json['time_window_end'] as String?,
  serviceTimeS: (json['service_time_s'] as num?)?.toInt() ?? 60,
  priority: (json['priority'] as num?)?.toInt() ?? 0,
  sequence: (json['sequence'] as num?)?.toInt(),
  eta: json['eta'] as String?,
  status: json['status'] as String? ?? 'pending',
  failureReason: json['failure_reason'] as String?,
  hasPhoto: json['has_photo'] as bool? ?? false,
  proofNote: json['proof_note'] as String?,
  notes: json['notes'] as String?,
  completedAt: json['completed_at'] as String?,
);

Map<String, dynamic> _$StopToJson(_Stop instance) => <String, dynamic>{
  'id': instance.id,
  'raw_address': instance.rawAddress,
  'complements': instance.complements,
  'package_count': instance.packageCount,
  'location': instance.location?.toJson(),
  'geocode_source': instance.geocodeSource,
  'geocode_confidence': instance.geocodeConfidence,
  'label': instance.label,
  'district': instance.district,
  'needs_review': instance.needsReview,
  'time_window_start': instance.timeWindowStart,
  'time_window_end': instance.timeWindowEnd,
  'service_time_s': instance.serviceTimeS,
  'priority': instance.priority,
  'sequence': instance.sequence,
  'eta': instance.eta,
  'status': instance.status,
  'failure_reason': instance.failureReason,
  'has_photo': instance.hasPhoto,
  'proof_note': instance.proofNote,
  'notes': instance.notes,
  'completed_at': instance.completedAt,
};

_Leg _$LegFromJson(Map<String, dynamic> json) => _Leg(
  idx: (json['idx'] as num).toInt(),
  fromStopId: json['from_stop_id'] as String?,
  toStopId: json['to_stop_id'] as String?,
  polyline6: json['polyline6'] as String,
  distanceM: (json['distance_m'] as num).toInt(),
  durationS: (json['duration_s'] as num).toInt(),
);

Map<String, dynamic> _$LegToJson(_Leg instance) => <String, dynamic>{
  'idx': instance.idx,
  'from_stop_id': instance.fromStopId,
  'to_stop_id': instance.toStopId,
  'polyline6': instance.polyline6,
  'distance_m': instance.distanceM,
  'duration_s': instance.durationS,
};

_Unassigned _$UnassignedFromJson(Map<String, dynamic> json) => _Unassigned(
  stopId: json['stop_id'] as String,
  reason: json['reason'] as String,
);

Map<String, dynamic> _$UnassignedToJson(_Unassigned instance) =>
    <String, dynamic>{'stop_id': instance.stopId, 'reason': instance.reason};

_RouteDetail _$RouteDetailFromJson(Map<String, dynamic> json) => _RouteDetail(
  id: json['id'] as String,
  name: json['name'] as String,
  status: json['status'] as String,
  timezone: json['timezone'] as String?,
  departureAt: json['departure_at'] as String?,
  start: json['start'] == null
      ? null
      : LonLat.fromJson(json['start'] as Map<String, dynamic>),
  startAddress: json['start_address'] as String?,
  endMode: json['end_mode'] as String? ?? 'none',
  end: json['end'] == null
      ? null
      : LonLat.fromJson(json['end'] as Map<String, dynamic>),
  endAddress: json['end_address'] as String?,
  totalDistanceM: (json['total_distance_m'] as num?)?.toInt(),
  totalDurationS: (json['total_duration_s'] as num?)?.toInt(),
  originalDistanceM: (json['original_distance_m'] as num?)?.toInt(),
  currentLeg: (json['current_leg'] as num?)?.toInt() ?? 0,
  startedAt: json['started_at'] as String?,
  finishedAt: json['finished_at'] as String?,
  stops:
      (json['stops'] as List<dynamic>?)
          ?.map((e) => Stop.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  legs:
      (json['legs'] as List<dynamic>?)
          ?.map((e) => Leg.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  unassigned:
      (json['unassigned'] as List<dynamic>?)
          ?.map((e) => Unassigned.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$RouteDetailToJson(_RouteDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'timezone': instance.timezone,
      'departure_at': instance.departureAt,
      'start': instance.start?.toJson(),
      'start_address': instance.startAddress,
      'end_mode': instance.endMode,
      'end': instance.end?.toJson(),
      'end_address': instance.endAddress,
      'total_distance_m': instance.totalDistanceM,
      'total_duration_s': instance.totalDurationS,
      'original_distance_m': instance.originalDistanceM,
      'current_leg': instance.currentLeg,
      'started_at': instance.startedAt,
      'finished_at': instance.finishedAt,
      'stops': instance.stops.map((e) => e.toJson()).toList(),
      'legs': instance.legs.map((e) => e.toJson()).toList(),
      'unassigned': instance.unassigned.map((e) => e.toJson()).toList(),
    };

_AddSummary _$AddSummaryFromJson(Map<String, dynamic> json) => _AddSummary(
  entries: (json['entries'] as num).toInt(),
  stops: (json['stops'] as num).toInt(),
  grouped: (json['grouped'] as num).toInt(),
);

Map<String, dynamic> _$AddSummaryToJson(_AddSummary instance) =>
    <String, dynamic>{
      'entries': instance.entries,
      'stops': instance.stops,
      'grouped': instance.grouped,
    };
