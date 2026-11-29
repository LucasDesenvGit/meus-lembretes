import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';
import 'package:meus_lembretes/plataforma/notificacoes/avisos.dart';

import '../apoio/android_falso.dart';
import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

late RepositorioLembretes repo;
late AndroidFalso android;

Future<void> abrir(WidgetTester tester, {Brightness? brilho}) async {
  tester.view.physicalSize = const Size(390 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (brilho != null) {
    tester.platformDispatcher.platformBrightnessTestValue = brilho;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  await tester.pumpWidget(
    MeusLembretesApp(lembretes: repo, agora: agora, avisos: Avisos()),
  );
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pump();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

/// Cria um lembrete pela folha, no [dia] e na [hora] dos atalhos.
Future<void> criar(
  WidgetTester tester,
  String titulo, {
  String dia = 'Amanhã',
  String? hora = '18:00',
}) async {
  final vazia = find.text('Criar o primeiro lembrete');
  await tocar(
    tester,
    vazia.evaluate().isNotEmpty ? vazia : find.byType(FloatingActionButton),
  );
  await tester.enterText(
    find.widgetWithText(TextField, 'O que lembrar?'),
    titulo,
  );
  await tocar(tester, find.widgetWithText(ChoiceChip, dia));
  if (hora != null) await tocar(tester, find.widgetWithText(ChoiceChip, hora));
  await tocar(tester, find.text('Salvar'));
}

Finder get quadro => find.text('Avisar na hora certa?');

void main() {
  setUp(() async {
    android = AndroidFalso()..instalar();
    repo = RepositorioLembretes(await bancoDeTeste(), agora: agora);
  });

  testWidgets(
    'o primeiro lembrete com aviso explica antes de pedir, e Permitir pede ao Android',
    (tester) async {
      await abrir(tester);
      await criar(tester, 'Ligar para o dentista');

      expect(quadro, findsOneWidget);
      expect(
        find.text(
          'Para tocar “Ligar para o dentista” amanhã às 18:00, o Meus Lembretes '
          'precisa mostrar notificações.\n\nO app não usa a internet: nada sai '
          'do seu celular.',
        ),
        findsOneWidget,
      );
      expect(
        android.de('requestNotificationsPermission'),
        isEmpty,
        reason: 'o Android só pergunta depois',
      );

      await tocar(tester, find.text('Permitir'));
      expect(android.de('requestNotificationsPermission'), hasLength(1));
      expect(
        await repo.pendentes(),
        hasLength(1),
        reason: 'o lembrete já estava salvo',
      );
    },
  );

  testWidgets('Agora não: não pede, e não pergunta de novo nesta abertura', (
    tester,
  ) async {
    await abrir(tester);
    await criar(tester, 'Ligar para o dentista');
    await tocar(tester, find.text('Agora não'));
    expect(android.de('requestNotificationsPermission'), isEmpty);

    await criar(tester, 'Reunião');
    expect(quadro, findsNothing);
  });

  testWidgets(
    'não pergunta o que não vai avisar, nem com os avisos já ligados',
    (tester) async {
      await abrir(tester);
      await criar(tester, 'Comprar lâmpadas', dia: 'Sem data', hora: null);
      expect(quadro, findsNothing, reason: 'sem data não avisa');

      await criar(tester, 'Tomar o remédio', dia: 'Hoje', hora: null);
      expect(
        quadro,
        findsNothing,
        reason: 'o dia todo de hoje avisaria às 9h, que já passou',
      );

      android.ligadas = true;
      await criar(tester, 'Reunião');
      expect(quadro, findsNothing, reason: 'já estão ligados');
    },
  );

  testWidgets('Ajustes mostra os avisos desligados e liga com um toque', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ajustes'),
      ),
    );
    expect(find.text('Avisos desligados'), findsOneWidget);

    await tocar(tester, find.text('Avisos desligados'));
    expect(android.de('requestNotificationsPermission'), hasLength(1));
    expect(find.text('Avisos ligados'), findsOneWidget);
  });

  for (final brilho in Brightness.values) {
    testWidgets(
      'tema ${brilho == Brightness.dark ? 'escuro' : 'claro'}: o quadro segue as diretrizes de acessibilidade',
      (tester) async {
        final semantica = tester.ensureSemantics();
        await abrir(tester, brilho: brilho);
        await criar(tester, 'Ligar para o dentista');
        expect(quadro, findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      },
    );
  }
}
