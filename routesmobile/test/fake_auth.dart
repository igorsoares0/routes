import 'dart:async';

import 'package:routesmobile/core/auth/auth_service.dart';

/// Login falso para testes (o Firebase precisa do aparelho).
class FakeAuth extends AuthService {
  FakeAuth({this.user});

  AuthUser? user;
  final _ctrl = StreamController<AuthUser?>.broadcast();
  final calls = <String>[];
  AuthError? failWith;
  int tokenRefreshes = 0;

  static const driver = AuthUser(
    uid: 'u1',
    email: 'carlos@exemplo.com',
    displayName: 'Carlos Alberto',
  );

  @override
  Stream<AuthUser?> get changes async* {
    yield user;
    yield* _ctrl.stream;
  }

  @override
  AuthUser? get current => user;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    if (forceRefresh) tokenRefreshes++;
    return user == null ? null : 'token-$tokenRefreshes';
  }

  void _set(AuthUser? u) {
    user = u;
    _ctrl.add(u);
  }

  @override
  Future<void> signInWithGoogle() async {
    calls.add('google');
    if (failWith != null) throw failWith!;
    _set(driver);
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    calls.add('email:$email');
    if (failWith != null) throw failWith!;
    _set(AuthUser(uid: 'u2', email: email));
  }

  @override
  Future<void> createAccount(String email, String password) async {
    calls.add('create:$email');
    if (failWith != null) throw failWith!;
    _set(AuthUser(uid: 'u3', email: email));
  }

  @override
  Future<void> sendPasswordReset(String email) async =>
      calls.add('reset:$email');

  @override
  Future<void> signOut() async {
    calls.add('signout');
    _set(null);
  }
}
