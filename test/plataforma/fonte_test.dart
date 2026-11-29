import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/plataforma/licencas.dart';
import 'package:meus_lembretes/plataforma/tema/tema.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('o tema usa a Plus Jakarta Sans nos dois temas (ADR 0005)', () {
    for (final brilho in Brightness.values) {
      final tema = temaDoApp(brilho);
      expect(tema.textTheme.bodyLarge?.fontFamily, familiaDaFonte);
      expect(tema.textTheme.headlineLarge?.fontFamily, familiaDaFonte);
    }
  });

  test('a fonte vai no app com os cinco pesos que as telas usam', () async {
    final manifesto =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final familia = manifesto.cast<Map<String, dynamic>>().singleWhere(
      (f) => f['family'] == familiaDaFonte,
    );
    final pesos = (familia['fonts'] as List)
        .map((f) => (f as Map<String, dynamic>)['weight'] ?? 400)
        .toSet();
    expect(pesos, {400, 500, 600, 700, 800});
  });

  test('a licença da fonte aparece na tela de licenças (OFL 1.1)', () async {
    registrarLicencas();
    final licencas = await LicenseRegistry.licenses.toList();
    final daFonte = licencas.where((l) => l.packages.contains(familiaDaFonte));
    expect(daFonte, hasLength(1));
    final texto = daFonte.single.paragraphs.map((p) => p.text).join('\n');
    expect(texto, contains('SIL OPEN FONT LICENSE Version 1.1'));
    expect(texto, contains('The Plus Jakarta Sans Project Authors'));
  });
}
