import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_error_text.dart';

/// Entrar ou criar conta com e-mail e senha; "esqueci a senha" manda o link do Firebase.
class EmailLoginScreen extends ConsumerStatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  ConsumerState<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends ConsumerState<EmailLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _say(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _submit() async {
    final auth = ref.read(authServiceProvider);
    final email = _email.text.trim(), password = _password.text;
    setState(() => _busy = true);
    try {
      if (_signUp) {
        await auth.createAccount(email, password);
      } else {
        await auth.signInWithEmail(email, password);
      }
      // O roteador percebe o login e segue sozinho.
    } on AuthError catch (e) {
      if (mounted) _say(authErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final l = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (email.isEmpty) return _say(l.authErrorEmail);
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      // Mesma mensagem com ou sem conta: não revela quem tem cadastro.
      _say(l.emailResetSent);
    } on AuthError catch (e) {
      if (e.code == 'invalid_email' || e.code == 'network') {
        _say(authErrorText(l, e));
      } else {
        _say(l.emailResetSent);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ready = _email.text.trim().isNotEmpty && _password.text.length >= 6;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l.commonBack,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  onPressed: () => context.pop(),
                ),
                Text(
                  _signUp ? l.emailTitleSignUp : l.emailTitleSignIn,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.emailField),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _hide,
              autofillHints: [
                _signUp ? AutofillHints.newPassword : AutofillHints.password,
              ],
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => ready && !_busy ? _submit() : null,
              decoration: InputDecoration(
                labelText: l.passwordField,
                helperText: _signUp ? l.passwordHint : null,
                suffixIcon: IconButton(
                  tooltip: l.passwordField,
                  icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: _signUp ? l.emailSignUp : l.emailSignIn,
              loading: _busy,
              onPressed: ready ? _submit : null,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _signUp = !_signUp),
              child: Text(_signUp ? l.emailToSignIn : l.emailToSignUp),
            ),
            if (!_signUp)
              TextButton(
                onPressed: _busy ? null : _forgot,
                child: Text(l.emailForgot),
              ),
          ],
        ),
      ),
    );
  }
}
