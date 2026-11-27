import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/features/settings/data/me_repository.dart';
import 'package:routesmobile/features/settings/domain/me.dart';

/// Conta falsa (GET/PATCH /v1/me) para testes.
class FakeMe extends MeRepository {
  FakeMe() : super(ApiClient());

  Me me = const Me(
    id: 'u1',
    email: 'carlos@exemplo.com',
    displayName: 'Carlos Alberto',
    locale: 'pt-BR',
  );
  final patches = <Map<String, dynamic>>[];
  bool deleted = false;

  @override
  Future<Me> get() async => me;

  @override
  Future<Me> patch(Map<String, dynamic> body) async {
    patches.add(body);
    final p = (body['prefs'] as Map<String, dynamic>?) ?? {};
    me = me.copyWith(
      locale: body['locale'] as String? ?? me.locale,
      prefs: me.prefs.copyWith(
        units: p['units'] as String? ?? me.prefs.units,
        serviceTimeS: p['service_time_s'] as int? ?? me.prefs.serviceTimeS,
        proofOnDelivery:
            p['proof_on_delivery'] as bool? ?? me.prefs.proofOnDelivery,
        navApp: p.containsKey('nav_app')
            ? (p['nav_app'] == 'auto' ? null : p['nav_app'] as String?)
            : me.prefs.navApp,
      ),
    );
    return me;
  }

  @override
  Future<Map<String, dynamic>> export() async => {'account': {}, 'routes': []};

  @override
  Future<void> delete() async => deleted = true;
}
