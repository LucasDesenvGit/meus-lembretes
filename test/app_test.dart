import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import 'apoio/banco_de_teste.dart';

late RepositorioLembretes repo;

/// Abre o app, com o banco vazio, no tema do celular em [brilho].
Future<void> abrirApp(WidgetTester tester, Brightness brilho) async {
  tester.platformDispatcher.platformBrightnessTestValue = brilho;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(
    MeusLembretesApp(lembretes: repo, agora: () => DateTime(2026, 11, 28, 9)),
  );
  await tester.pumpAndSettle();
}

/// Toca na [aba] da barra de baixo (o título da tela tem o mesmo nome).
Future<void> irPara(WidgetTester tester, String aba) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(aba)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async => repo = RepositorioLembretes(await bancoDeTeste()));

  for (final brilho in Brightness.values) {
    group('tema ${brilho == Brightness.dark ? 'escuro' : 'claro'}', () {
      testWidgets('abre no Hoje e troca para a Agenda pela barra de baixo', (
        tester,
      ) async {
        await abrirApp(tester, brilho);
        expect(find.text('Nada para lembrar ainda'), findsOneWidget);

        await irPara(tester, 'Agenda');
        expect(find.text('novembro de 2026'), findsOneWidget);
        expect(find.text('Nada para lembrar ainda'), findsNothing);

        await irPara(tester, 'Ajustes');
        expect(find.text('Tudo fica neste celular'), findsOneWidget);

        await irPara(tester, 'Hoje');
        expect(find.text('Nada para lembrar ainda'), findsOneWidget);
      });

      testWidgets('Ajustes › Licenças abre a tela de licenças', (tester) async {
        await abrirApp(tester, brilho);
        await irPara(tester, 'Ajustes');
        await tester.tap(find.text('Licenças'));
        await tester.pumpAndSettle();
        expect(find.byType(LicensePage), findsOneWidget);
      });

      testWidgets('usa o tema do celular', (tester) async {
        await abrirApp(tester, brilho);
        final contexto = tester.element(find.byType(Inicio));
        expect(Theme.of(contexto).brightness, brilho);
      });

      testWidgets('segue as diretrizes de acessibilidade do Android', (
        tester,
      ) async {
        final semantica = tester.ensureSemantics();
        await abrirApp(tester, brilho);
        for (final aba in ['Hoje', 'Agenda', 'Ajustes']) {
          await irPara(tester, aba);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        semantica.dispose();
      });

      testWidgets(
        'aguenta a fonte do sistema em 200% num celular pequeno (WCAG 1.4.4)',
        (tester) async {
          tester.view.physicalSize = const Size(320 * 3, 568 * 3);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await abrirApp(tester, brilho);
          expect(tester.takeException(), isNull);
          for (final aba in ['Agenda', 'Ajustes']) {
            await irPara(tester, aba);
            expect(tester.takeException(), isNull);
          }
        },
      );
    });
  }

  group('as abas ficam vivas (#37)', () {
    /// Toca na [aba] e mostra um quadro só: o que aparece sem esperar o banco.
    Future<void> tocarSemEsperar(WidgetTester tester, String aba) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(aba),
        ),
      );
      await tester.pump();
    }

    testWidgets('voltar para o Hoje mostra os lembretes na hora, sem '
        'piscar vazio', (tester) async {
      await repo.criar(titulo: 'Pagar a luz', data: DateTime(2026, 11, 28));
      await abrirApp(tester, Brightness.light);
      for (final aba in ['Agenda', 'Ajustes']) {
        await irPara(tester, aba);
        await tocarSemEsperar(tester, 'Hoje');
        expect(
          find.text('Pagar a luz'),
          findsOneWidget,
          reason: 'voltando de $aba',
        );
      }
    });

    testWidgets('o que muda com o Hoje escondido já aparece ao voltar', (
      tester,
    ) async {
      await repo.criar(titulo: 'Pagar a luz', data: DateTime(2026, 11, 28));
      await abrirApp(tester, Brightness.light);
      await irPara(tester, 'Agenda');
      await repo.criar(titulo: 'Ligar para o dentista');
      await tester.pumpAndSettle();
      await tocarSemEsperar(tester, 'Hoje');
      expect(find.text('Pagar a luz'), findsOneWidget);
      expect(find.text('Ligar para o dentista'), findsOneWidget);
    });

    testWidgets('a Agenda volta no dia que estava escolhido', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrirApp(tester, Brightness.light);
      await irPara(tester, 'Agenda');
      await tester.tap(find.bySemanticsLabel(RegExp(r'^30 de novembro')));
      await tester.pumpAndSettle();
      final titulo = find.text('segunda-feira, 30 de novembro');
      expect(titulo, findsOneWidget);
      await irPara(tester, 'Hoje');
      await tocarSemEsperar(tester, 'Agenda');
      expect(titulo, findsOneWidget);
      semantica.dispose();
    });

    testWidgets('a aba escondida não aparece para o leitor de tela', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await abrirApp(tester, Brightness.light);
      expect(find.semantics.byLabel(RegExp('Nada para lembrar')), findsOne);
      expect(find.semantics.byLabel(RegExp('Tudo fica neste')), findsNothing);
      await irPara(tester, 'Ajustes');
      expect(find.semantics.byLabel(RegExp('Nada para lembrar')), findsNothing);
      expect(find.semantics.byLabel(RegExp('Tudo fica neste')), findsOne);
      semantica.dispose();
    });
  });
}
