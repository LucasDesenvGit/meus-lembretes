import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/ajustes/tela_ajustes.dart';
import 'package:meus_lembretes/lembretes/copia_de_seguranca.dart';
import 'package:meus_lembretes/lembretes/repeticao.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';
import 'package:meus_lembretes/plataforma/banco/banco.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Sábado, 28/11/2026, 9h.
DateTime agora() => DateTime(2026, 11, 28, 9);

/// Um banco em arquivo, numa pasta temporária: a cópia lê o arquivo.
Future<RepositorioLembretes> repoEmArquivo(String nome) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final pasta = Directory.systemTemp.createTempSync('meus_lembretes_');
  addTearDown(() => pasta.deleteSync(recursive: true));
  final banco = await abrirBanco(
    fabrica: databaseFactoryFfiNoIsolate,
    caminho: '${pasta.path}/$nome.db',
  );
  addTearDown(banco.close);
  return RepositorioLembretes(banco, agora: agora);
}

void main() {
  setUp(() {
    sqfliteFfiInit();
    // A cópia abre o arquivo pela fábrica padrão do sqflite.
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test('nomeDaCopia', () {
    expect(nomeDaCopia(agora()), 'meus-lembretes-2026-11-28.db');
  });

  test('exportar e ler de volta dá os mesmos lembretes', () async {
    final repo = await repoEmArquivo('origem');
    await repo.criar(
      titulo: 'Pagar a luz',
      data: DateTime(2026, 12, 10),
      repeticao: TodoMes(10),
    );
    final feito = await repo.criar(
      titulo: 'Tomar o remédio',
      data: DateTime(2026, 11, 28),
    );
    await repo.concluir(feito.id!);
    await repo.criar(titulo: 'Comprar lâmpadas', nota: 'LED');

    final bytes = await bytesDaCopia(repo.banco);
    expect(String.fromCharCodes(bytes.sublist(0, 15)), 'SQLite format 3');
    expect(await lembretesDaCopia(bytes), await repo.todos());
  });

  test('uma cópia de antes da #8 ganha as colunas novas e é lida', () async {
    final pasta = Directory.systemTemp.createTempSync('meus_lembretes_');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final antiga = await databaseFactoryFfiNoIsolate.openDatabase(
      '${pasta.path}/antiga.db',
    );
    await antiga.execute(
      'CREATE TABLE Lembrete (Id INTEGER NOT NULL CONSTRAINT PK_Lembrete PRIMARY KEY AUTOINCREMENT, '
      'Titulo TEXT NOT NULL, Nota TEXT, Data TEXT, Hora TEXT, ConcluidoEm TEXT, CriadoEm TEXT NOT NULL)',
    );
    await antiga.insert('Lembrete', {
      'Titulo': 'Da versão velha',
      'Data': '2026-12-01',
      'CriadoEm': '2026-11-01T10:00:00',
    });
    await antiga.close();

    final lidos = await lembretesDaCopia(
      File('${pasta.path}/antiga.db').readAsBytesSync(),
    );
    expect(lidos.single.titulo, 'Da versão velha');
    expect(lidos.single.repeticao, isNull);
    expect(lidos.single.adiadoPara, isNull);
  });

  test('recusa o que não é cópia do app', () async {
    await expectLater(
      lembretesDaCopia(Uint8List.fromList(List.filled(200, 7))),
      throwsFormatException,
      reason: 'não é SQLite',
    );

    final pasta = Directory.systemTemp.createTempSync('meus_lembretes_');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final outro = await databaseFactoryFfiNoIsolate.openDatabase(
      '${pasta.path}/outro.db',
    );
    await outro.execute('CREATE TABLE Contato (Nome TEXT)');
    await outro.close();
    await expectLater(
      lembretesDaCopia(File('${pasta.path}/outro.db').readAsBytesSync()),
      throwsFormatException,
      reason: 'é SQLite, mas de outro app',
    );
  });

  test('substituirTudo troca tudo, avisa e não reaproveita ids', () async {
    final repo = await repoEmArquivo('destino');
    for (var i = 0; i < 3; i++) {
      await repo.criar(titulo: 'velho $i');
    }
    var avisos = 0;
    repo.addListener(() => avisos++);

    final copia = await repoEmArquivo('copia');
    final veio = await copia.criar(
      titulo: 'da cópia',
      data: DateTime(2026, 12, 1),
    );

    await repo.substituirTudo(await copia.todos());
    expect((await repo.todos()).map((l) => l.titulo), ['da cópia']);
    expect((await repo.todos()).single.id, veio.id);
    expect(avisos, 1);

    final novo = await repo.criar(titulo: 'novo');
    expect(
      novo.id,
      greaterThan(3),
      reason: 'o AUTOINCREMENT lembra o maior id que já existiu aqui',
    );
  });

  group('na tela de Ajustes', () {
    late RepositorioLembretes repo;
    late Uint8List copiaBoa;
    String? salvoComNome;
    Uint8List? salvoBytes;
    Uint8List? paraEscolher;

    setUp(() async {
      repo = await repoEmArquivo('app');
      await repo.criar(titulo: 'Deste celular');
      final outro = await repoEmArquivo('outro');
      await outro.criar(titulo: 'Da cópia 1', data: DateTime(2026, 12, 1));
      await outro.criar(titulo: 'Da cópia 2');
      copiaBoa = await bytesDaCopia(outro.banco);
      salvoComNome = null;
      salvoBytes = null;
    });

    Future<void> abrir(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 1100 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(),
          home: Scaffold(
            body: TelaAjustes(
              lembretes: repo,
              agora: agora,
              salvarArquivo: (nome, bytes) async {
                salvoComNome = nome;
                salvoBytes = bytes;
                return true;
              },
              escolherArquivo: () async => paraEscolher,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('exportar guarda o arquivo do banco, com o nome do dia', (
      tester,
    ) async {
      await abrir(tester);
      await tester.runAsync(() async {
        await tester.tap(find.text('Exportar uma cópia'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(salvoComNome, 'meus-lembretes-2026-11-28.db');
      expect(
        String.fromCharCodes(salvoBytes!.sublist(0, 15)),
        'SQLite format 3',
      );
      expect(find.textContaining('Cópia guardada.'), findsOneWidget);
    });

    testWidgets('importar mostra quantos vêm e troca só depois de confirmar', (
      tester,
    ) async {
      paraEscolher = copiaBoa;
      await abrir(tester);
      await tester.runAsync(() async {
        await tester.tap(find.text('Importar uma cópia'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      expect(find.text('Trocar pelos lembretes da cópia?'), findsOneWidget);
      expect(
        find.text(
          'A cópia tem 2 lembretes (2 pendentes). Os 1 lembrete deste celular '
          'vão ser trocados por eles, e isso não dá para desfazer.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(repo.todos))!.single.titulo,
        'Deste celular',
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Importar uma cópia'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      // O import começou no relógio de verdade (runAsync): a troca também.
      await tester.runAsync(() async {
        await tester.tap(find.text('Trocar'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      expect(find.text('Cópia importada: 2 lembretes.'), findsOneWidget);
      expect((await tester.runAsync(repo.todos))!.map((l) => l.titulo), [
        'Da cópia 1',
        'Da cópia 2',
      ]);
    });

    testWidgets('arquivo que não é cópia: diz, e não troca nada', (
      tester,
    ) async {
      paraEscolher = Uint8List.fromList(List.filled(200, 7));
      await abrir(tester);
      await tester.runAsync(() async {
        await tester.tap(find.text('Importar uma cópia'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(
        find.text('Esse arquivo não é uma cópia do Meus Lembretes.'),
        findsOneWidget,
      );
      expect(
        (await tester.runAsync(repo.todos))!.single.titulo,
        'Deste celular',
      );
    });

    testWidgets('a seção segue as diretrizes de acessibilidade', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantica.dispose();
    });
  });
}
