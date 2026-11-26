import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../app/env.dart';

/// Quem está logado (só o que o app precisa).
class AuthUser {
  const AuthUser({required this.uid, this.email, this.displayName});

  final String uid;
  final String? email;
  final String? displayName;

  /// "Carlos Alberto" → "CA"; sem nome → primeira letra do e-mail.
  String get initials {
    final name = (displayName ?? '').trim();
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      return (parts.first[0] + (parts.length > 1 ? parts.last[0] : ''))
          .toUpperCase();
    }
    final mail = (email ?? '').trim();
    return mail.isEmpty ? '?' : mail[0].toUpperCase();
  }
}

/// Erro de login com um código estável, traduzido na tela (doc §19).
class AuthError implements Exception {
  AuthError(this.code);

  /// canceled | invalid_credentials | email_in_use | weak_password | invalid_email |
  /// too_many_requests | network | unknown
  final String code;

  @override
  String toString() => 'AuthError($code)';
}

/// Login pelo Firebase (doc §16): Google e e-mail/senha. Apple entra com a versão iPhone.
class AuthService {
  AuthService({fb.FirebaseAuth? auth}) : _authOverride = auth;

  final fb.FirebaseAuth? _authOverride;
  fb.FirebaseAuth get _auth => _authOverride ?? fb.FirebaseAuth.instance;
  bool _googleReady = false;

  Stream<AuthUser?> get changes => _auth.authStateChanges().map(_map);

  AuthUser? get current => _map(_auth.currentUser);

  /// Token para a API. [forceRefresh] depois de um 401 (doc §16).
  Future<String?> idToken({bool forceRefresh = false}) async =>
      _auth.currentUser?.getIdToken(forceRefresh);

  Future<void> signInWithGoogle() async {
    try {
      final google = GoogleSignIn.instance;
      if (!_googleReady) {
        await google.initialize(serverClientId: Env.googleServerClientId);
        _googleReady = true;
      }
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw AuthError('unknown');
      await _auth.signInWithCredential(
        fb.GoogleAuthProvider.credential(idToken: idToken),
      );
    } on GoogleSignInException catch (e) {
      throw AuthError(
        e.code == GoogleSignInExceptionCode.canceled ? 'canceled' : 'unknown',
      );
    } on fb.FirebaseAuthException catch (e) {
      throw AuthError(_code(e));
    }
  }

  Future<void> signInWithEmail(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  Future<void> createAccount(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  Future<void> signOut() async {
    if (_googleReady) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  Future<void> _guard(Future<Object?> Function() call) async {
    try {
      await call();
    } on fb.FirebaseAuthException catch (e) {
      throw AuthError(_code(e));
    }
  }

  static String _code(fb.FirebaseAuthException e) => switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-login-credentials' => 'invalid_credentials',
    'email-already-in-use' => 'email_in_use',
    'weak-password' => 'weak_password',
    'invalid-email' => 'invalid_email',
    'too-many-requests' => 'too_many_requests',
    'network-request-failed' => 'network',
    _ => 'unknown',
  };

  static AuthUser? _map(fb.User? u) => u == null
      ? null
      : AuthUser(uid: u.uid, email: u.email, displayName: u.displayName);
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Quem está logado agora; muda quando entra ou sai.
final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authServiceProvider).changes,
);
