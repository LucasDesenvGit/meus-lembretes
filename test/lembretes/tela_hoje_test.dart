import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/repeticao.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';
import 'package:meus_lembretes/lembretes/tela_concluidos.dart';
import 'package:meus_lembretes/lembretes/tela_hoje.dart';
import 'package:meus_lembretes/plataforma/tema/paleta.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

late RepositorioLembretes repo;

/// O dia do protótipo da #3: um atrasado, três de hoje (um feito), um nos
/// próximos dias, um sem data e um para depois de 7 dias.
Future<void> diaDoPrototipo() async {
  final hoje = DateTime(2026, 11, 28);
  await repo.criar(
    titulo: 'Pagar a conta de luz',
    data: DateTime(2026, 11, 27),
    hora: (horas: 18, minutos: 0),
  );
  final remedio = await repo.criar(
    titulo: 'Tomar o remédio',
    data: hoje,
    hora: (horas: 8, minutos: 0),
  );
  await repo.concluir(remedio.id!);
  await repo.criar(
    titulo: 'Ligar para o dentista',
    data: hoje,
    hora: (horas: 10, minutos: 30),
  );
  await repo.criar(
    titulo: 'Reunião com a equipe',
    nota: 'pauta no e-mail\nsegunda linha',
    data: hoje,
    hora: (horas: 14, minutos: 0),
  );
  await repo.criar(titulo: 'Aniversário da Ana', data: DateTime(2026, 11, 30));
  await repo.criar(titulo: 'Comprar lâmpadas para a sala');
  await repo.criar(titulo: 'Renovar a CNH', data: DateTime(2026, 12, 20));
}

Future<void> abrir(WidgetTester tester, {Brightness? brilho}) async {
  if (brilho != null) {
    tester.platformDispatcher.platformBrightnessTestValue = brilho;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  await tester.pumpWidget(MeusLembretesApp(lembretes: repo, agora: agora));
  await tester.pumpAndSettle();
}

/// Os títulos na ordem em que aparecem na tela.
List<String> titulosNaTela(WidgetTester tester, List<String> candidatos) {
  final posicoes = {
    for (final t in candidatos)
      if (find.text(t).evaluate().isNotEmpty)
        t: tester.getTopLeft(find.text(t)).dy,
  };
  return posicoes.keys.toList()
    ..sort((a, b) => posicoes[a]!.compareTo(posicoes[b]!));
}

void main() {
  setUp(() async {
    repo = RepositorioLembretes(await bancoDeTeste(), agora: agora);
  });

  testWidgets('sem nenhum lembrete, a tela ensina o que vai aparecer', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.text('sábado, 28 de novembro'), findsOneWidget);
    expect(find.text('Nada para lembrar ainda'), findsOneWidget);
  });

  testWidgets('mostra o resumo e os grupos, na ordem, com a contagem', (
    tester,
  ) async {
    await diaDoPrototipo();
    // Alta o bastante para a lista inteira caber (a ListView só monta o visível).
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrir(tester);

    expect(find.text('Bom dia!'), findsOneWidget);
    expect(find.text('2 lembretes para hoje'), findsOneWidget);
    expect(find.text('e 1 atrasado'), findsOneWidget);
    expect(find.bySemanticsLabel('1 de 3 feitos hoje'), findsOneWidget);

    expect(
      titulosNaTela(tester, [
        'ATRASADOS',
        'Pagar a conta de luz',
        'HOJE',
        'Ligar para o dentista',
        'Reunião com a equipe',
        'PRÓXIMOS 7 DIAS',
        'Aniversário da Ana',
        'SEM DATA',
        'Comprar lâmpadas para a sala',
      ]),
      [
        'ATRASADOS',
        'Pagar a conta de luz',
        'HOJE',
        'Ligar para o dentista',
        'Reunião com a equipe',
        'PRÓXIMOS 7 DIAS',
        'Aniversário da Ana',
        'SEM DATA',
        'Comprar lâmpadas para a sala',
      ],
    );
    expect(find.bySemanticsLabel('Atrasados, 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Hoje, 2'), findsOneWidget);

    expect(find.text('ontem, 18:00'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
    expect(
      find.text('pauta no e-mail'),
      findsOneWidget,
      reason: 'só a 1ª linha da nota',
    );
    expect(find.text('seg., 30 de nov.'), findsOneWidget);

    expect(
      find.text('Renovar a CNH'),
      findsNothing,
      reason: 'depois de 7 dias fica na Agenda',
    );

    // #38: o feito hoje fica no fim, riscado, com a hora em que foi feito.
    await tester.scrollUntilVisible(find.text('feito às 09:00'), 200);
    expect(find.bySemanticsLabel('Feitos hoje, 1'), findsOneWidget);
    expect(find.byTooltip('Reabrir “Tomar o remédio”'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('FEITOS HOJE')).dy,
      greaterThan(
        tester.getTopLeft(find.text('Comprar lâmpadas para a sala')).dy,
      ),
      reason: 'depois do Sem data',
    );
  });

  testWidgets('concluir com um toque, e Desfazer na barra de aviso', (
    tester,
  ) async {
    await diaDoPrototipo();
    await abrir(tester);

    await tester.tap(find.byTooltip('Concluir “Ligar para o dentista”'));
    await tester.pump();
    expect(
      find.byTooltip('Reabrir “Ligar para o dentista”'),
      findsOneWidget,
      reason: 'risca antes de sair',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Concluir “Ligar para o dentista”'), findsNothing);
    expect(find.text('Concluído: Ligar para o dentista'), findsOneWidget);
    expect(find.text('1 lembrete para hoje'), findsOneWidget);
    expect(find.bySemanticsLabel('2 de 3 feitos hoje'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('Ligar para o dentista'), findsOneWidget);
    expect(find.text('2 lembretes para hoje'), findsOneWidget);
  });

  testWidgets('o feito vai riscado para os Feitos hoje, e o visto desmarca '
      '(#38)', (tester) async {
    await diaDoPrototipo();
    await abrir(tester);

    await tester.tap(find.byTooltip('Concluir “Ligar para o dentista”'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    final reabrir = find.byTooltip('Reabrir “Ligar para o dentista”');
    await tester.scrollUntilVisible(
      reabrir,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.bySemanticsLabel('Feitos hoje, 2'), findsOneWidget);
    expect(
      tester.getTopLeft(reabrir).dy,
      lessThan(
        tester.getTopLeft(find.byTooltip('Reabrir “Tomar o remédio”')).dy,
      ),
      reason: 'o mais recente primeiro',
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing, reason: 'fecha sozinha');

    await tester.tap(reabrir);
    await tester.pumpAndSettle();
    expect(
      find.text('Voltou para os pendentes: Ligar para o dentista'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Feitos hoje, 1'), findsOneWidget);
    expect(
      (await repo.pendentes()).map((l) => l.titulo),
      contains('Ligar para o dentista'),
    );
  });

  testWidgets('tocar de novo enquanto risca desiste de concluir (#38)', (
    tester,
  ) async {
    await diaDoPrototipo();
    await abrir(tester);

    await tester.tap(find.byTooltip('Concluir “Ligar para o dentista”'));
    await tester.pump();
    await tester.tap(find.byTooltip('Reabrir “Ligar para o dentista”'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Concluir “Ligar para o dentista”'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect((await repo.concluidos()).map((l) => l.titulo), ['Tomar o remédio']);
  });

  testWidgets('desmarcar o que se repete o traz de volta para hoje, sem '
      'sobrar cópia (#38)', (tester) async {
    final academia = await repo.criar(
      titulo: 'Academia',
      data: DateTime(2026, 11, 28),
      hora: (horas: 7, minutos: 0),
      repeticao: const TodoDia(),
    );
    await abrir(tester);

    await tester.tap(find.byTooltip('Concluir “Academia”'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    final reabrir = find.byTooltip('Reabrir “Academia”');
    await tester.scrollUntilVisible(
      reabrir,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(reabrir);
    await tester.pumpAndSettle();

    expect(await repo.pendentes(), [academia]);
    expect(await repo.concluidos(), isEmpty);
  });

  testWidgets('nos Concluídos, a vez feita volta para o repetido, e o '
      'Desfazer conclui de novo (#38)', (tester) async {
    final academia = await repo.criar(
      titulo: 'Academia',
      data: DateTime(2026, 11, 28),
      hora: (horas: 7, minutos: 0),
      repeticao: const TodoDia(),
    );
    await repo.concluir(academia.id!);
    await abrir(tester);

    await tester.tap(find.text('Concluídos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reabrir “Academia”'));
    await tester.pumpAndSettle();
    expect(await repo.pendentes(), [academia]);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((await repo.buscar(academia.id!))!.data, DateTime(2026, 11, 29));
    expect(await repo.concluidos(), hasLength(1));
  });

  testWidgets('o círculo vazio já mostra o visto, na cor da borda (#39)', (
    tester,
  ) async {
    await diaDoPrototipo();
    await abrir(tester);
    Icon vistoDe(String tooltip) => tester.widget<Icon>(
      find.descendant(
        of: find.byTooltip(tooltip),
        matching: find.byIcon(Icons.check_rounded),
      ),
    );
    final p = tester.element(find.byType(TelaHoje)).paleta;

    expect(vistoDe('Concluir “Ligar para o dentista”').color, p.borda);
    expect(
      vistoDe('Concluir “Pagar a conta de luz”').color,
      p.negativo,
      reason: 'atrasado',
    );

    await tester.tap(find.byTooltip('Concluir “Ligar para o dentista”'));
    await tester.pump();
    expect(vistoDe('Reabrir “Ligar para o dentista”').color, p.positivoTexto);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'sem animação, quando o sistema pede menos movimento (WCAG 2.3.3)',
    (tester) async {
      await diaDoPrototipo();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await abrir(tester);

      await tester.tap(find.byTooltip('Concluir “Ligar para o dentista”'));
      await tester.pump();
      await tester.pump();
      expect(find.byTooltip('Concluir “Ligar para o dentista”'), findsNothing);
    },
  );

  testWidgets('Concluídos abre a lista dos feitos e reabre com um toque', (
    tester,
  ) async {
    await diaDoPrototipo();
    await abrir(tester);

    await tester.tap(find.text('Concluídos'));
    await tester.pumpAndSettle();
    expect(find.byType(TelaConcluidos), findsOneWidget);
    expect(find.text('Tomar o remédio'), findsOneWidget);
    expect(find.text('feito hoje, 09:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Reabrir “Tomar o remédio”'));
    await tester.pumpAndSettle();
    expect(find.text('Nada concluído ainda'), findsOneWidget);
    expect(
      find.text('Voltou para os pendentes: Tomar o remédio'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tomar o remédio'),
      findsOneWidget,
      reason: 'voltou para Hoje',
    );
    expect(find.text('3 lembretes para hoje'), findsOneWidget);
  });

  for (final brilho in Brightness.values) {
    final nome = brilho == Brightness.dark ? 'escuro' : 'claro';

    testWidgets(
      'tema $nome: segue as diretrizes de acessibilidade do Android',
      (tester) async {
        await diaDoPrototipo();
        final semantica = tester.ensureSemantics();
        await abrir(tester, brilho: brilho);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(find.text('Concluídos'));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      },
    );

    testWidgets(
      'tema $nome: aguenta a fonte em 200% num celular pequeno (WCAG 1.4.4)',
      (tester) async {
        await diaDoPrototipo();
        tester.view.physicalSize = const Size(320 * 3, 568 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await abrir(tester, brilho: brilho);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Concluídos'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
