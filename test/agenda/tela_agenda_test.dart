import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/folha_lembrete.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

late RepositorioLembretes repo;

Future<void> abrirAgenda(
  WidgetTester tester, {
  Brightness? brilho,
  Size tamanho = const Size(390, 1000),
}) async {
  tester.view.physicalSize = tamanho * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (brilho != null) {
    tester.platformDispatcher.platformBrightnessTestValue = brilho;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  await tester.pumpWidget(MeusLembretesApp(lembretes: repo, agora: agora));
  await tester.pumpAndSettle();
  await tocar(
    tester,
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Agenda'),
    ),
  );
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pump();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Finder dia(String rotulo) => find.bySemanticsLabel(rotulo);

void main() {
  setUp(() async {
    repo = RepositorioLembretes(await bancoDeTeste(), agora: agora);
    final remedio = await repo.criar(
      titulo: 'Tomar o remédio',
      data: DateTime(2026, 11, 28),
      hora: (horas: 8, minutos: 0),
    );
    await repo.concluir(remedio.id!);
    await repo.criar(
      titulo: 'Ligar para o dentista',
      data: DateTime(2026, 11, 28),
      hora: (horas: 10, minutos: 30),
    );
    await repo.criar(
      titulo: 'Pagar a conta de luz',
      data: DateTime(2026, 11, 27),
    );
    await repo.criar(
      titulo: 'Aniversário da Ana',
      data: DateTime(2026, 11, 30),
    );
    await repo.criar(titulo: 'Ceia de Natal', data: DateTime(2026, 12, 24));
  });

  testWidgets(
    'abre no mês de hoje, com o dia de hoje escolhido e a lista dele',
    (tester) async {
      await abrirAgenda(tester);
      expect(find.text('novembro de 2026'), findsOneWidget);
      expect(find.text('sábado, 28 de novembro'), findsOneWidget);
      expect(find.text('2 lembretes · 1 feito'), findsOneWidget);
      expect(
        find.text('Tomar o remédio'),
        findsOneWidget,
        reason: 'o feito aparece riscado na Agenda',
      );
      expect(find.text('Ligar para o dentista'), findsOneWidget);
      expect(dia('28 de novembro, hoje, 2 lembretes'), findsOneWidget);
      expect(dia('27 de novembro, 1 lembrete, 1 atrasado'), findsOneWidget);
    },
  );

  testWidgets('tocar num dia mostra os lembretes dele', (tester) async {
    await abrirAgenda(tester);
    await tocar(tester, dia('30 de novembro, 1 lembrete'));
    expect(find.text('segunda-feira, 30 de novembro'), findsOneWidget);
    expect(find.text('Aniversário da Ana'), findsOneWidget);
    expect(find.text('Ligar para o dentista'), findsNothing);

    await tocar(tester, dia('3 de novembro'));
    expect(find.text('Nada neste dia'), findsOneWidget);
  });

  testWidgets('as setas e o deslizar trocam o mês, e Hoje volta', (
    tester,
  ) async {
    await abrirAgenda(tester);
    await tocar(tester, find.byTooltip('Próximo mês'));
    expect(find.text('dezembro de 2026'), findsOneWidget);
    expect(dia('24 de dezembro, 1 lembrete'), findsOneWidget);

    await tester.fling(find.text('Q').first, const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('janeiro de 2027'), findsOneWidget);

    await tocar(tester, find.byTooltip('Mês anterior'));
    await tocar(tester, find.byTooltip('Mês anterior'));
    expect(find.text('novembro de 2026'), findsOneWidget);

    await tocar(tester, find.byTooltip('Próximo mês'));
    await tocar(tester, find.widgetWithText(FilledButton, 'Hoje'));
    expect(find.text('novembro de 2026'), findsOneWidget);
    expect(find.text('sábado, 28 de novembro'), findsOneWidget);
  });

  testWidgets('o título sobe de nível: meses do ano, depois anos (Nielsen 4)', (
    tester,
  ) async {
    await abrirAgenda(tester);
    await tocar(tester, find.text('novembro de 2026'));
    expect(find.text('2026'), findsOneWidget);
    await tocar(tester, find.text('2026'));
    expect(find.text('2020–2031'), findsOneWidget);
    await tocar(tester, find.text('2027'));
    expect(
      find.text('2027'),
      findsOneWidget,
      reason: 'de volta aos meses, em 2027',
    );
    await tocar(tester, find.text('mar.'));
    expect(find.text('março de 2027'), findsOneWidget);
  });

  testWidgets('voltar do Android desce para os dias antes de sair da Agenda', (
    tester,
  ) async {
    await abrirAgenda(tester);
    await tocar(tester, find.text('novembro de 2026'));
    expect(find.text('2026'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('novembro de 2026'), findsOneWidget);
  });

  testWidgets('o + da Agenda cria no dia escolhido', (tester) async {
    await abrirAgenda(tester);
    await tocar(tester, dia('30 de novembro, 1 lembrete'));
    await tocar(tester, find.byTooltip('Novo lembrete'));
    expect(find.byType(FolhaDoLembrete), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'seg., 30 de nov.'),
          )
          .selected,
      isTrue,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'O que lembrar?'),
      'Comprar o bolo',
    );
    await tocar(tester, find.text('Salvar'));
    expect(find.text('Comprar o bolo'), findsOneWidget);
    expect(find.text('2 lembretes'), findsOneWidget);
  });

  testWidgets('concluir e reabrir pela Agenda, com Desfazer', (tester) async {
    await abrirAgenda(tester);
    await tocar(tester, find.byTooltip('Concluir “Ligar para o dentista”'));
    expect(find.text('Concluído: Ligar para o dentista'), findsOneWidget);
    expect(find.text('2 lembretes · 2 feitos'), findsOneWidget);
    await tocar(tester, find.text('Desfazer'));
    expect(find.text('2 lembretes · 1 feito'), findsOneWidget);
  });

  for (final brilho in Brightness.values) {
    final nome = brilho == Brightness.dark ? 'escuro' : 'claro';

    testWidgets(
      'tema $nome: segue as diretrizes de acessibilidade do Android',
      (tester) async {
        final semantica = tester.ensureSemantics();
        await abrirAgenda(tester, brilho: brilho);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tocar(tester, find.text('novembro de 2026'));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      },
    );

    testWidgets(
      'tema $nome: aguenta a fonte em 200% num celular pequeno (WCAG 1.4.4)',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrirAgenda(
          tester,
          brilho: brilho,
          tamanho: const Size(320, 568),
        );
        expect(tester.takeException(), isNull);
        await tocar(tester, find.textContaining('novembro de 2026'));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
