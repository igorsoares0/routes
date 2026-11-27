import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

import '../../../app/env.dart';
import '../../../core/api/api_client.dart';
import '../../settings/domain/me.dart';
import '../../settings/presentation/me_controller.dart';

/// O que a loja oferece: preço já na moeda local e dias de teste (offering default, doc §17).
class Offer {
  const Offer({
    required this.price,
    required this.trialDays,
    this.simulated = false,
  });

  final String price; // "R$ 29,90"
  final int trialDays;
  final bool simulated;
}

/// A pessoa fechou a tela da loja sem comprar: não é erro.
class PurchaseCancelled implements Exception {}

/// Compra do Pro (RF-51, RF-52): loja de verdade pelo RevenueCat, ou compra simulada no
/// servidor de desenvolvimento quando o app é gerado sem a chave do RevenueCat.
abstract class Purchases {
  Future<Offer?> offer();

  /// Compra (começa o teste grátis). Devolve o plano já confirmado pelo servidor.
  Future<Plan> buy();

  /// RF-52: restaurar compras (outro celular, reinstalação).
  Future<Plan> restore();
}

class SimulatedPurchases implements Purchases {
  SimulatedPurchases(this._api);
  final ApiClient _api;

  @override
  Future<Offer?> offer() async =>
      const Offer(price: 'R\$ 29,90', trialDays: 7, simulated: true);

  @override
  Future<Plan> buy() async => Plan.fromJson(
    await _api.post<Map<String, dynamic>>(
      '/v1/billing/fake',
      data: {'action': 'buy'},
    ),
  );

  @override
  Future<Plan> restore() async => Plan.fromJson(
    await _api.post<Map<String, dynamic>>('/v1/billing/refresh'),
  );
}

/// Loja de verdade (Google Play / App Store) pelo SDK do RevenueCat (doc §17).
///
/// - app_user_id = users.id (o mesmo que o servidor usa nos avisos).
/// - Vale o entitlement `pro`, nunca o produto; e quem decide é o servidor: depois de comprar
///   ou restaurar, o app pede a conferência (POST /v1/billing/refresh) e usa o que voltar.
class RevenueCatPurchases implements Purchases {
  RevenueCatPurchases(this._apiKey, this._api, this._userId);

  final String _apiKey;
  final ApiClient _api;
  final Future<String?> Function() _userId;
  Future<void>? _setup;
  rc.Package? _package;

  Future<void> _ready() async {
    final id = await _userId();
    if (id == null) throw StateError('sem conta');
    _setup ??= rc.Purchases.configure(
      rc.PurchasesConfiguration(_apiKey)..appUserID = id,
    );
    await _setup;
    // Outra conta entrou no mesmo celular: a compra fica com quem está logado
    if (await rc.Purchases.appUserID != id) await rc.Purchases.logIn(id);
  }

  Future<rc.Package?> _monthly() async {
    final current = (await rc.Purchases.getOfferings()).current;
    return _package =
        current?.monthly ?? current?.availablePackages.firstOrNull;
  }

  @override
  Future<Offer?> offer() async {
    await _ready();
    final p = await _monthly();
    if (p == null) return null;
    return Offer(
      price: p.storeProduct.priceString,
      trialDays: trialDays(p.storeProduct),
    );
  }

  @override
  Future<Plan> buy() async {
    await _ready();
    final p = _package ?? await _monthly();
    if (p == null) throw StateError('sem produto na loja');
    try {
      await rc.Purchases.purchase(rc.PurchaseParams.package(p));
    } on PlatformException catch (e) {
      if (rc.PurchasesErrorHelper.getErrorCode(e) ==
          rc.PurchasesErrorCode.purchaseCancelledError) {
        throw PurchaseCancelled();
      }
      rethrow;
    }
    return _serverPlan();
  }

  @override
  Future<Plan> restore() async {
    await _ready();
    await rc.Purchases.restorePurchases();
    return _serverPlan();
  }

  Future<Plan> _serverPlan() async => Plan.fromJson(
    await _api.post<Map<String, dynamic>>('/v1/billing/refresh'),
  );
}

/// Dias de teste grátis do produto (Google Play: fase grátis; App Store: preço introdutório).
int trialDays(rc.StoreProduct p) {
  int days(rc.PeriodUnit unit, int n) =>
      n *
      switch (unit) {
        rc.PeriodUnit.day => 1,
        rc.PeriodUnit.week => 7,
        rc.PeriodUnit.month => 30,
        rc.PeriodUnit.year => 365,
        rc.PeriodUnit.unknown => 0,
      };
  final free = p.defaultOption?.freePhase?.billingPeriod;
  if (free != null) return days(free.unit, free.value);
  final intro = p.introductoryPrice;
  if (intro != null && intro.price == 0) {
    return days(intro.periodUnit, intro.periodNumberOfUnits);
  }
  return 0;
}

final purchasesProvider = Provider<Purchases>((ref) {
  final api = ref.watch(apiClientProvider);
  if (Env.revenuecatAndroidKey.isNotEmpty && Platform.isAndroid) {
    return RevenueCatPurchases(
      Env.revenuecatAndroidKey,
      api,
      () async => (await ref.read(meControllerProvider.future))?.id,
    );
  }
  return SimulatedPurchases(api);
});
