import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/folha_lembrete.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

late RepositorioLembretes repo;

Future<void> abrir(
  WidgetTester tester, {
  Brightness? brilho,
  Size tamanho = const Size(390, 900),
}) async {
  // Por padrão, alta o bastante para a folha aberta e a lista caberem.
  tester.view.physicalSize = tamanho * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (brilho != null) {
    tester.platformDispatcher.platformBrightnessTestValue = brilho;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  await tester.pumpWidget(MeusLembretesApp(lembretes: repo, agora: agora));
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  // Redesenha depois de rolar, senão o toque cai onde o alvo estava antes.
  await tester.pump();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Finder get campoTitulo => find.widgetWithText(TextField, 'O que lembrar?');
Finder get campoNota => find.widgetWithText(TextField, 'Nota (opcional)');
Finder atalho(String texto) => find.widgetWithText(ChoiceChip, texto);

void main() {
  testesDoContrasteDosSeletores();
  setUp(() async {
    repo = RepositorioLembretes(await bancoDeTeste(), agora: agora);
  });

  testWidgets('o botão Novo lembrete abre a folha, já em Hoje e no dia todo', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Criar o primeiro lembrete'));

    expect(find.byType(FolhaDoLembrete), findsOneWidget);
    expect(find.text('Novo lembrete'), findsWidgets);
    expect(tester.widget<ChoiceChip>(atalho('Hoje')).selected, isTrue);
    expect(tester.widget<ChoiceChip>(atalho('Dia todo')).selected, isTrue);
    expect(
      find.text('Para hoje, o dia todo: a hora já passou, sem aviso.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'vazia, a tela tem só o botão do meio; com lembrete, o flutuante volta',
    (tester) async {
      await abrir(tester);
      expect(find.text('Criar o primeiro lembrete'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);

      await repo.criar(titulo: 'Comprar lâmpadas');
      await tester.pumpAndSettle();
      expect(find.text('Criar o primeiro lembrete'), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Novo lembrete'), findsOneWidget);
    },
  );

  testWidgets(
    'sem título não salva, e o erro diz o campo e o que falta (WCAG 3.3.1)',
    (tester) async {
      await abrir(tester);
      await tocar(tester, find.text('Criar o primeiro lembrete'));
      await tester.enterText(campoTitulo, '   ');
      await tocar(tester, find.text('Salvar'));

      expect(find.text('Escreva o que lembrar.'), findsOneWidget);
      expect(
        find.byType(FolhaDoLembrete),
        findsOneWidget,
        reason: 'a folha continua aberta',
      );
      expect(await repo.pendentes(), isEmpty);

      await tester.enterText(campoTitulo, 'A');
      await tester.pump();
      expect(
        find.text('Escreva o que lembrar.'),
        findsNothing,
        reason: 'o erro some ao escrever',
      );
    },
  );

  testWidgets('cria para amanhã às 18h e a barra de aviso diz para quando', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Criar o primeiro lembrete'));
    await tester.enterText(campoTitulo, 'Buscar o bolo');
    await tester.enterText(campoNota, 'na padaria da esquina');
    await tocar(tester, atalho('Amanhã'));
    await tocar(tester, atalho('18:00'));
    expect(find.text('O celular avisa amanhã às 18:00.'), findsOneWidget);
    await tocar(tester, find.text('Salvar'));

    expect(find.byType(FolhaDoLembrete), findsNothing);
    expect(find.text('Criado para amanhã às 18:00'), findsOneWidget);
    expect(find.text('PRÓXIMOS 7 DIAS'), findsOneWidget);
    expect(find.text('Buscar o bolo'), findsOneWidget);
    expect(find.text('amanhã, 18:00'), findsOneWidget);

    final criado = (await repo.pendentes()).single;
    expect(criado.nota, 'na padaria da esquina');
    expect(criado.data, DateTime(2026, 11, 29));
    expect(criado.hora, (horas: 18, minutos: 0));
  });

  testWidgets('Sem data esconde a hora e o lembrete vai para Sem data', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Criar o primeiro lembrete'));
    await tester.enterText(campoTitulo, 'Comprar lâmpadas');
    await tocar(tester, atalho('18:00'));
    await tocar(tester, atalho('Sem data'));

    expect(find.text('Hora'), findsNothing);
    expect(
      find.text('Sem data: fica no grupo Sem data, sem aviso.'),
      findsOneWidget,
    );
    await tocar(tester, find.text('Salvar'));

    final criado = (await repo.pendentes()).single;
    expect(criado.data, isNull);
    expect(
      criado.hora,
      isNull,
      reason: 'a hora escolhida antes não fica sem a data',
    );
  });

  testWidgets(
    'Outra data e Outra hora abrem os seletores do Material, em português',
    (tester) async {
      await abrir(tester);
      await tocar(tester, find.text('Criar o primeiro lembrete'));
      await tester.enterText(campoTitulo, 'Aniversário da Ana');

      await tocar(tester, atalho('Outra data'));
      expect(find.text('Escolha o dia'), findsOneWidget);
      // O seletor monta também o mês vizinho; o primeiro 30 é o de novembro.
      await tocar(tester, find.text('30').first);
      await tocar(tester, find.text('OK'));
      expect(
        tester.widget<ChoiceChip>(atalho('seg., 30 de nov.')).selected,
        isTrue,
      );

      await tocar(tester, atalho('Outra'));
      expect(find.text('Escolha a hora'), findsOneWidget);
      await tocar(tester, find.text('OK'));
      expect(
        find.text('O celular avisa seg., 30 de nov. às 10:00.'),
        findsOneWidget,
        reason: 'começa na próxima hora cheia',
      );
    },
  );

  testWidgets('tocar no lembrete abre a edição, que salva o que mudou', (
    tester,
  ) async {
    final criado = await repo.criar(
      titulo: 'Ligar para o dentista',
      data: DateTime(2026, 11, 28),
      hora: (horas: 10, minutos: 30),
    );
    await abrir(tester);
    await tocar(tester, find.text('Ligar para o dentista'));

    expect(find.text('Editar lembrete'), findsOneWidget);
    expect(find.text('O celular avisa hoje às 10:30.'), findsOneWidget);
    await tester.enterText(campoTitulo, 'Ligar para a dentista');
    await tocar(tester, find.text('Salvar'));

    expect(find.text('Salvo: Ligar para a dentista'), findsOneWidget);
    expect(find.text('Ligar para a dentista'), findsOneWidget);
    final salvo = (await repo.buscar(criado.id!))!;
    expect(salvo.titulo, 'Ligar para a dentista');
    expect(salvo.hora, (horas: 10, minutos: 30));
    expect(salvo.criadoEm, criado.criadoEm);
  });

  testWidgets(
    'excluir não pergunta: tira da lista e oferece Desfazer (Nielsen 3)',
    (tester) async {
      final criado = await repo.criar(titulo: 'Comprar lâmpadas', nota: 'LED');
      await abrir(tester);
      await tocar(tester, find.text('Comprar lâmpadas'));
      await tocar(tester, find.byTooltip('Excluir'));

      expect(find.text('Comprar lâmpadas'), findsNothing);
      expect(find.text('Excluído: Comprar lâmpadas'), findsOneWidget);
      expect(await repo.buscar(criado.id!), isNull);

      await tocar(tester, find.text('Desfazer'));
      expect(find.text('Comprar lâmpadas'), findsOneWidget);
      expect(await repo.buscar(criado.id!), criado);
    },
  );

  testWidgets('Cancelar e o X fecham sem gravar nada', (tester) async {
    await abrir(tester);
    for (final fechar in [
      find.text('Cancelar'),
      find.byTooltip('Fechar sem salvar'),
    ]) {
      await tocar(tester, find.text('Criar o primeiro lembrete'));
      await tester.enterText(campoTitulo, 'Não era para salvar');
      await tocar(tester, fechar);
      expect(find.byType(FolhaDoLembrete), findsNothing);
    }
    expect(await repo.pendentes(), isEmpty);
  });

  for (final brilho in Brightness.values) {
    final nome = brilho == Brightness.dark ? 'escuro' : 'claro';

    testWidgets(
      'tema $nome: a folha segue as diretrizes de acessibilidade do Android',
      (tester) async {
        await repo.criar(
          titulo: 'Ligar para o dentista',
          data: DateTime(2026, 11, 28),
        );
        final semantica = tester.ensureSemantics();
        await abrir(tester, brilho: brilho);
        await tocar(tester, find.text('Ligar para o dentista'));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      },
    );

    testWidgets(
      'tema $nome: a folha aguenta a fonte em 200% num celular pequeno (WCAG 1.4.4)',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(tester, brilho: brilho, tamanho: const Size(320, 568));

        await tocar(tester, find.text('Criar o primeiro lembrete'));
        expect(tester.takeException(), isNull);
        await tocar(tester, find.text('Salvar'));
        expect(find.text('Escreva o que lembrar.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void testesDoContrasteDosSeletores() {
  for (final brilho in Brightness.values) {
    testWidgets(
      'tema ${brilho == Brightness.dark ? 'escuro' : 'claro'}: os seletores de data e hora têm contraste (WCAG 1.4.3)',
      (tester) async {
        final semantica = tester.ensureSemantics();
        await abrir(tester, brilho: brilho);
        await tocar(tester, find.text('Criar o primeiro lembrete'));
        await tocar(tester, atalho('Outra data'));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tocar(tester, find.text('OK'));
        await tocar(tester, atalho('Outra'));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      },
    );
  }
}
