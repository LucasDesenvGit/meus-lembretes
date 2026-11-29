import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/falar_lembrete.dart';
import 'package:meus_lembretes/lembretes/folha_lembrete.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/repeticao.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';
import 'package:meus_lembretes/plataforma/voz.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

late RepositorioLembretes repo;

/// O reconhecimento de voz de mentira: o teste diz o que ele "ouviu".
class VozFalsa implements Voz {
  VozFalsa({this.permissao = true, this.funciona = true});

  bool permissao;
  bool funciona;
  var preparou = 0;
  var ouvindo = false;
  var cancelou = false;
  void Function(String, bool)? _aoOuvir;
  void Function(FalhaDaVoz)? _aoFalhar;

  @override
  Future<bool> temPermissao() async => permissao;

  @override
  Future<bool> preparar() async {
    preparou++;
    return funciona && permissao;
  }

  @override
  Future<void> ouvir({
    required void Function(String texto, bool terminou) aoOuvir,
    required void Function(FalhaDaVoz falha) aoFalhar,
  }) async {
    _aoOuvir = aoOuvir;
    _aoFalhar = aoFalhar;
    ouvindo = true;
  }

  @override
  Future<void> parar() async => ouvindo = false;

  @override
  Future<void> cancelar() async {
    ouvindo = false;
    cancelou = true;
  }

  /// A frase chegando aos pedaços e, por fim, inteira.
  void falar(String frase) {
    _aoOuvir!(frase.split(' ').first, false);
    _aoOuvir!(frase, true);
    ouvindo = false;
  }

  void falarParcial(String texto) => _aoOuvir!(texto, false);

  void falhar(FalhaDaVoz falha) {
    ouvindo = false;
    _aoFalhar!(falha);
  }
}

Future<void> abrir(WidgetTester tester, Voz voz) async {
  tester.view.physicalSize = const Size(390, 900) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MeusLembretesApp(lembretes: repo, agora: agora, voz: voz),
  );
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pump();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Finder get botaoDaTelaVazia => find.text('Falar um lembrete').last;

void main() {
  setUp(() async {
    repo = RepositorioLembretes(await bancoDeTeste(), agora: agora);
  });

  testWidgets('o microfone fica na tela vazia e, com lembretes, em cima do '
      'Novo lembrete', (tester) async {
    await abrir(tester, VozFalsa());
    expect(find.widgetWithText(OutlinedButton, 'Falar um lembrete'), findsOne);

    await repo.criar(titulo: 'Comprar lâmpadas');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Falar um lembrete'), findsOneWidget);
    expect(find.text('Novo lembrete'), findsOneWidget);
  });

  testWidgets('sem a voz (nos outros testes), não aparece o microfone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MeusLembretesApp(lembretes: repo, agora: agora));
    await tester.pumpAndSettle();
    expect(find.text('Falar um lembrete'), findsNothing);
  });

  testWidgets('falou, criou: a barra diz o que entendeu, e Desfazer apaga', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    expect(find.text('Pode falar'), findsOneWidget);
    expect(voz.ouvindo, isTrue);

    voz.falar('me lembra de pagar a conta de luz sexta às nove');
    await tester.pumpAndSettle();

    expect(find.byType(FolhaDeFalar), findsNothing);
    expect(
      find.text('Pagar a conta de luz · sex., 4 de dez. às 09:00'),
      findsOneWidget,
    );
    final [criado] = await repo.pendentes();
    expect(criado.titulo, 'Pagar a conta de luz');
    expect(criado.data, DateTime(2026, 12, 4));
    expect(criado.hora, (horas: 9, minutos: 0));

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(await repo.pendentes(), isEmpty);
  });

  testWidgets('mostra o que está ouvindo enquanto a pessoa fala', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    voz.falarParcial('pagar a luz');
    await tester.pump();
    expect(find.text('“pagar a luz”'), findsOneWidget);
  });

  testWidgets('com dúvida, abre a folha preenchida e diz o que conferir', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    voz.falar('dentista sexta ou sábado');
    await tester.pumpAndSettle();

    expect(find.byType(FolhaDoLembrete), findsOneWidget);
    expect(
      find.text(
        'Confira o que o app entendeu de “dentista sexta ou sábado”. '
        'Tem mais de uma data.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'O que lembrar?'))
          .controller!
          .text,
      'Dentista',
    );
    expect(await repo.pendentes(), isEmpty, reason: 'nada criado sem salvar');

    await tocar(tester, find.text('Salvar'));
    final [criado] = await repo.pendentes();
    expect(criado.titulo, 'Dentista');
    expect(criado.data, DateTime(2026, 12, 4));
  });

  testWidgets('sem entender o que lembrar, a frase inteira vira o título', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    voz.falar('amanhã às 9');
    await tester.pumpAndSettle();

    expect(find.textContaining('Faltou o que lembrar.'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'O que lembrar?'))
          .controller!
          .text,
      'amanhã às 9',
    );
  });

  testWidgets('a frase escrita passa pelo mesmo leitor, e a voz para', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);

    await tester.enterText(
      find.widgetWithText(TextField, 'Ou escreva aqui'),
      'comprar pão amanhã',
    );
    await tester.pump();
    expect(voz.cancelou, isTrue);
    expect(find.text('Escreva o lembrete'), findsOneWidget);

    await tocar(tester, find.byTooltip('Criar o lembrete'));
    expect(find.text('Comprar pão · amanhã, o dia todo'), findsOneWidget);
    final [criado] = await repo.pendentes();
    expect(criado.titulo, 'Comprar pão');
  });

  testWidgets('antes do pedido do Android, explica para que é o microfone', (
    tester,
  ) async {
    final voz = VozFalsa(permissao: false);
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);

    expect(find.text('Falar usa o microfone'), findsOneWidget);
    expect(voz.preparou, 0, reason: 'não pede antes de explicar');

    voz.permissao = true; // a pessoa permitiu no quadro do Android
    await tocar(tester, find.text('Permitir o microfone'));
    expect(voz.preparou, 1);
    expect(find.text('Pode falar'), findsOneWidget);
  });

  testWidgets('permissão negada: diz onde ligar, e o campo de escrever fica', (
    tester,
  ) async {
    final voz = VozFalsa(permissao: false);
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    await tocar(tester, find.text('Permitir o microfone'));

    expect(find.text('Sem acesso ao microfone'), findsOneWidget);
    expect(find.text('Falar de novo'), findsNothing);
    expect(find.widgetWithText(TextField, 'Ou escreva aqui'), findsOneWidget);
  });

  testWidgets('celular sem reconhecimento de voz: oferece escrever', (
    tester,
  ) async {
    await abrir(tester, VozFalsa(funciona: false));
    await tocar(tester, botaoDaTelaVazia);
    expect(find.text('O reconhecimento de voz não funcionou'), findsOneWidget);
  });

  testWidgets('não ouviu: Falar de novo volta a ouvir', (tester) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    voz.falhar(FalhaDaVoz.naoOuviu);
    await tester.pump();
    expect(find.text('Não ouvi nada'), findsOneWidget);

    await tocar(tester, find.text('Falar de novo'));
    expect(voz.preparou, 2);
    expect(find.text('Pode falar'), findsOneWidget);
  });

  testWidgets('sem internet e sem o português baixado, explica', (
    tester,
  ) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    voz.falhar(FalhaDaVoz.semInternet);
    await tester.pump();
    expect(
      find.text('O reconhecimento de voz precisa de internet'),
      findsOneWidget,
    );
  });

  testWidgets('fechar a folha para de ouvir e não cria nada', (tester) async {
    final voz = VozFalsa();
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    await tocar(tester, find.byTooltip('Fechar'));
    expect(voz.cancelou, isTrue);
    expect(await repo.pendentes(), isEmpty);
  });

  testWidgets('a folha segue as regras de acessibilidade, com letra grande', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final voz = VozFalsa(permissao: false);
    await abrir(tester, voz);
    await tocar(tester, botaoDaTelaVazia);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    voz.permissao = true;
    await tocar(tester, find.text('Permitir o microfone'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    expect(tester.takeException(), isNull);
  });

  test('o texto do que entendeu tem a repetição no fim', () {
    final lembrete = Lembrete(
      titulo: 'Tomar remédio',
      data: DateTime(2026, 11, 29),
      hora: (horas: 8, minutos: 0),
      repeticao: const TodoDia(),
      criadoEm: agora(),
    );
    expect(
      textoDoQueEntendeu(lembrete, agora()),
      'Tomar remédio · amanhã às 08:00 · todo dia',
    );
    expect(
      textoDoQueEntendeu(
        Lembrete(titulo: 'Comprar pão', criadoEm: agora()),
        agora(),
      ),
      'Comprar pão · sem data',
    );
  });
}
