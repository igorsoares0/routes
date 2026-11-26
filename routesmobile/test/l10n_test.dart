import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Doc §19: todas as chaves existem nos três idiomas.
void main() {
  Map<String, dynamic> load(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
          as Map<String, dynamic>;

  Set<String> keys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  test('pt, en e es têm as mesmas chaves', () {
    final pt = keys(load('pt'));
    for (final lang in ['en', 'es']) {
      final other = keys(load(lang));
      expect(pt.difference(other), isEmpty, reason: 'faltando em $lang');
      expect(other.difference(pt), isEmpty, reason: 'sobrando em $lang');
    }
  });

  test('nenhum texto vazio', () {
    for (final lang in ['pt', 'en', 'es']) {
      final arb = load(lang);
      for (final k in keys(arb)) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '$lang: $k');
      }
    }
  });
}
