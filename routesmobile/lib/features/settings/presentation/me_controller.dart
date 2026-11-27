import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_service.dart';
import '../data/me_repository.dart';
import '../domain/me.dart';

/// A conta de quem está logado (GET /v1/me). Recarrega quando troca o usuário.
class MeController extends AsyncNotifier<Me?> {
  MeRepository get _repo => ref.read(meRepositoryProvider);

  @override
  Future<Me?> build() async {
    final user = await ref.watch(authStateProvider.future);
    if (user == null) return null;
    return ref.watch(meRepositoryProvider).get();
  }

  Future<void> patch(Map<String, dynamic> body) async {
    state = AsyncData(await _repo.patch(body));
  }

  Future<void> setPrefs(Map<String, dynamic> prefs) => patch({'prefs': prefs});
}

final meControllerProvider = AsyncNotifierProvider<MeController, Me?>(
  MeController.new,
);

/// Unidade de distância escolhida ("km" ou "mi"); km até a conta carregar.
/// Plano da conta (null enquanto a conta não carregou).
final planProvider = Provider<Plan?>(
  (ref) => ref.watch(meControllerProvider).value?.plan,
);

/// "Entregue" abre o comprovante? (Ajustes; padrão ligado, ADR-023)
final proofOnDeliveryProvider = Provider<bool>(
  (ref) => ref.watch(meControllerProvider).value?.prefs.proofOnDelivery ?? true,
);

final unitsProvider = Provider<String>(
  (ref) => ref.watch(meControllerProvider).value?.prefs.units ?? 'km',
);
