import 'package:freezed_annotation/freezed_annotation.dart';

part 'me.freezed.dart';
part 'me.g.dart';

/// Preferências (RF-02). nav_app null = automático (doc §19).
@freezed
abstract class Prefs with _$Prefs {
  const factory Prefs({
    @Default('km') String units,
    String? navApp,
    @Default(120) int serviceTimeS,
    // "Entregue" abre o comprovante (foto, observação); desligado marca direto (ADR-023)
    @Default(true) bool proofOnDelivery,
  }) = _Prefs;

  factory Prefs.fromJson(Map<String, dynamic> json) => _$PrefsFromJson(json);
}

/// Plano do usuário (doc §17): limites e uso de hoje, vindos do servidor.
@freezed
abstract class Plan with _$Plan {
  const Plan._();

  const factory Plan({
    @Default(false) bool pro,
    String? proUntil, // ISO 8601
    String? proStatus, // active | in_trial | billing_issue
    @Default(15) int maxStops,
    @Default(1) int optimizationsPerDay,
    @Default(0) int optimizationsToday,
  }) = _Plan;

  factory Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

  bool get free => !pro;
}

/// GET /v1/me.
@freezed
abstract class Me with _$Me {
  const factory Me({
    required String id,
    String? email,
    String? displayName,
    required String locale,
    String? country,
    @Default(Prefs()) Prefs prefs,
    Plan? plan,
  }) = _Me;

  factory Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);
}
