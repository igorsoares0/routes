import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/env.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/locale.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_error_text.dart';

/// Tela 1 do doc §6: login (mockup Main.dc.html). Google e e-mail; Apple só no iPhone.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busy = false;

  Future<void> _google() async {
    setState(() => _busy = true);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
      // O roteador percebe o login e segue sozinho.
    } on AuthError catch (e) {
      if (mounted && e.code != 'canceled') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authErrorText(AppLocalizations.of(context), e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final apple = defaultTargetPlatform == TargetPlatform.iOS;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(Icons.route, size: 20, color: c.onAccent),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l.appTitle,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const LanguageButton(),
                ],
              ),
              const Spacer(),
              Text(
                l.loginTitle,
                style: text.displaySmall?.copyWith(fontSize: 38),
              ),
              const SizedBox(height: 12),
              Text(l.loginBody, style: text.bodyLarge?.copyWith(color: c.ink2)),
              const SizedBox(height: 28),
              if (apple) ...[
                // Login com Apple: com a versão iPhone (precisa de conta de desenvolvedor Apple).
                SecondaryButton(
                  label: l.loginApple,
                  icon: Icons.apple,
                  variant: SecondaryVariant.ink,
                  height: 56,
                  onPressed: null,
                ),
                const SizedBox(height: 10),
              ],
              SecondaryButton(
                label: l.loginGoogle,
                icon: Icons.g_mobiledata,
                height: 56,
                onPressed: _busy ? null : _google,
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _busy ? null : () => context.push('/login/email'),
                child: Text(
                  l.loginEmail,
                  style: TextStyle(fontSize: 16, color: c.ink),
                ),
              ),
              const SizedBox(height: 6),
              _Terms(c: c, l: l),
            ],
          ),
        ),
      ),
    );
  }
}

class _Terms extends StatelessWidget {
  const _Terms({required this.c, required this.l});
  final RotasColors c;
  final AppLocalizations l;

  TapGestureRecognizer? _link(String url) => url.isEmpty
      ? null
      : (TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(url)));

  @override
  Widget build(BuildContext context) {
    final link = TextStyle(color: c.accentText, fontWeight: FontWeight.w600);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: l.loginTermsPrefix),
          TextSpan(
            text: l.loginTerms,
            style: link,
            recognizer: _link(Env.termsUrl),
          ),
          TextSpan(text: l.loginTermsAnd),
          TextSpan(
            text: l.loginPrivacy,
            style: link,
            recognizer: _link(Env.privacyUrl),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12.5, height: 1.5, color: c.muted),
    );
  }
}

/// Botão "Português ▾": troca o idioma do app (RF-05). Também usado nas Configurações.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      onPressed: () => pickLanguage(context, ref),
      icon: const Icon(Icons.language, size: 18),
      label: Text(l.languageName),
    );
  }
}

Future<void> pickLanguage(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  const options = [('pt', 'Português'), ('en', 'English'), ('es', 'Español')];
  final picked = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(l.languageSystem),
            onTap: () => Navigator.pop(context, 'system'),
          ),
          for (final (code, name) in options)
            ListTile(
              title: Text(name),
              onTap: () => Navigator.pop(context, code),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (picked == null) return;
  await ref
      .read(localeProvider.notifier)
      .set(picked == 'system' ? null : Locale(picked));
}
