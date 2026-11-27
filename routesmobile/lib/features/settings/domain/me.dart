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
  }) = _Me;

  factory Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);
}
