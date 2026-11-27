// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Prefs _$PrefsFromJson(Map<String, dynamic> json) => _Prefs(
  units: json['units'] as String? ?? 'km',
  navApp: json['nav_app'] as String?,
  serviceTimeS: (json['service_time_s'] as num?)?.toInt() ?? 120,
  proofOnDelivery: json['proof_on_delivery'] as bool? ?? true,
);

Map<String, dynamic> _$PrefsToJson(_Prefs instance) => <String, dynamic>{
  'units': instance.units,
  'nav_app': instance.navApp,
  'service_time_s': instance.serviceTimeS,
  'proof_on_delivery': instance.proofOnDelivery,
};

_Plan _$PlanFromJson(Map<String, dynamic> json) => _Plan(
  pro: json['pro'] as bool? ?? false,
  proUntil: json['pro_until'] as String?,
  proStatus: json['pro_status'] as String?,
  maxStops: (json['max_stops'] as num?)?.toInt() ?? 15,
  optimizationsPerDay: (json['optimizations_per_day'] as num?)?.toInt() ?? 1,
  optimizationsToday: (json['optimizations_today'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PlanToJson(_Plan instance) => <String, dynamic>{
  'pro': instance.pro,
  'pro_until': instance.proUntil,
  'pro_status': instance.proStatus,
  'max_stops': instance.maxStops,
  'optimizations_per_day': instance.optimizationsPerDay,
  'optimizations_today': instance.optimizationsToday,
};

_Me _$MeFromJson(Map<String, dynamic> json) => _Me(
  id: json['id'] as String,
  email: json['email'] as String?,
  displayName: json['display_name'] as String?,
  locale: json['locale'] as String,
  country: json['country'] as String?,
  prefs: json['prefs'] == null
      ? const Prefs()
      : Prefs.fromJson(json['prefs'] as Map<String, dynamic>),
  plan: json['plan'] == null
      ? null
      : Plan.fromJson(json['plan'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MeToJson(_Me instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'display_name': instance.displayName,
  'locale': instance.locale,
  'country': instance.country,
  'prefs': instance.prefs.toJson(),
  'plan': instance.plan?.toJson(),
};
