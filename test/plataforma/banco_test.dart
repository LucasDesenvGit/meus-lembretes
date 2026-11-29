import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/plataforma/banco/banco.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../apoio/banco_de_teste.dart';

Future<List<String>> colunasDe(Database banco, String tabela) async =>
    (await banco.rawQuery('PRAGMA table_info($tabela)'))
        .map((linha) => linha['name'] as String)
        .toList();

void main() {
  testesDaColunaAdiadoPara();
  group('comandosDoEsquema', () {
    final casos = <String, (String, List<String>)>{
      'separa pelo ponto e vírgula': (
        'CREATE TABLE A (X);\nCREATE TABLE B (Y);',
        ['CREATE TABLE A (X)', 'CREATE TABLE B (Y)'],
      ),
      'tira comentário de linha inteira e do fim da linha': (
        '-- um comentário; com ponto e vírgula\nCREATE TABLE A (X -- fim; também\n);',
        ['CREATE TABLE A (X \n)'],
      ),
      'ignora comando vazio e espaço sobrando': (
        '  ;\n\n;CREATE TABLE A (X);  ',
        ['CREATE TABLE A (X)'],
      ),
      'texto vazio não tem comando': ('', <String>[]),
    };
    casos.forEach((caso, entradaEsperado) {
      test(caso, () {
        expect(comandosDoEsquema(entradaEsperado.$1), entradaEsperado.$2);
      });
    });
  });

  test('o app abre com a tabela Lembrete e as colunas dela', () async {
    final banco = await bancoDeTeste();
    expect(await colunasDe(banco, 'Lembrete'), [
      'Id',
      'Titulo',
      'Nota',
      'Data',
      'Hora',
      'ConcluidoEm',
      'AdiadoPara',
      'Repeticao',
      'Origem',
      'CriadoEm',
    ]);
  });

  test('aplicar o esquema de novo não muda nada nem perde dados', () async {
    final banco = await bancoDeTeste();
    await banco.insert('Lembrete', {
      'Titulo': 'Pagar a luz',
      'CriadoEm': '2026-11-28T09:00:00',
    });
    final sql = await rootBundle.loadString('banco/01-estrutura.sql');
    await aplicarEsquema(banco, sql);
    await aplicarEsquema(banco, sql);
    final linhas = await banco.query('Lembrete');
    expect(linhas.single['Titulo'], 'Pagar a luz');
  });

  group('o banco recusa o que a regra não deixa', () {
    final casos = <String, Map<String, Object?>>{
      'título vazio': {'Titulo': '   ', 'CriadoEm': '2026-11-28T09:00:00'},
      'hora sem data': {
        'Titulo': 'Reunião',
        'Hora': '14:00',
        'CriadoEm': '2026-11-28T09:00:00',
      },
      'sem a hora de criação': {'Titulo': 'Reunião'},
    };
    casos.forEach((caso, linha) {
      test(caso, () async {
        final banco = await bancoDeTeste();
        await expectLater(
          banco.insert('Lembrete', linha),
          throwsA(isA<DatabaseException>()),
        );
      });
    });
  });

  group('adicionarColunaSeAusente', () {
    test('acrescenta a coluna uma vez só e mantém os dados', () async {
      final banco = await bancoDeTeste();
      await banco.insert('Lembrete', {
        'Titulo': 'Pagar a luz',
        'CriadoEm': '2026-11-28T09:00:00',
      });
      const coluna = (
        tabela: 'Lembrete',
        coluna: 'Teste',
        definicao: "TEXT NOT NULL DEFAULT 'x'",
      );
      await adicionarColunaSeAusente(banco, coluna);
      await adicionarColunaSeAusente(banco, coluna);

      expect(
        (await colunasDe(banco, 'Lembrete')).where((c) => c == 'Teste'),
        hasLength(1),
      );
      final linha = (await banco.query('Lembrete')).single;
      expect(linha['Titulo'], 'Pagar a luz');
      expect(linha['Teste'], 'x');
    });

    test('um banco de uma versão antiga chega ao esquema atual', () async {
      sqfliteFfiInit();
      final banco = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      addTearDown(banco.close);
      await banco.execute('CREATE TABLE Antiga (A TEXT)');
      await banco.insert('Antiga', {'A': 'velho'});

      await aplicarEsquema(
        banco,
        'CREATE TABLE IF NOT EXISTS Antiga (A TEXT, B TEXT)',
        colunas: const [(tabela: 'Antiga', coluna: 'B', definicao: 'TEXT')],
      );

      expect(await colunasDe(banco, 'Antiga'), ['A', 'B']);
      expect((await banco.query('Antiga')).single, {'A': 'velho', 'B': null});
    });
  });

  test('um comando que falha desfaz o esquema inteiro (transação)', () async {
    sqfliteFfiInit();
    final banco = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(banco.close);

    await expectLater(
      aplicarEsquema(banco, 'CREATE TABLE A (X); ISTO NÃO É SQL;'),
      throwsA(isA<DatabaseException>()),
    );
    final tabelas = await banco.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'A'",
    );
    expect(tabelas, isEmpty);
  });
}

void testesDaColunaAdiadoPara() {
  test('um banco de antes da #8 ganha a coluna AdiadoPara ao abrir, sem perder nada', () async {
    // Lê o esquema do asset: precisa do Flutter ligado antes.
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    final banco = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
    );
    addTearDown(banco.close);
    // A tabela como era na #5.
    await banco.execute(
      'CREATE TABLE Lembrete (Id INTEGER NOT NULL CONSTRAINT PK_Lembrete PRIMARY KEY AUTOINCREMENT, '
      'Titulo TEXT NOT NULL, Nota TEXT, Data TEXT, Hora TEXT, ConcluidoEm TEXT, CriadoEm TEXT NOT NULL)',
    );
    await banco.insert('Lembrete', {
      'Titulo': 'Pagar a luz',
      'CriadoEm': '2026-11-28T09:00:00',
    });

    await aplicarEsquema(
      banco,
      await rootBundle.loadString('banco/01-estrutura.sql'),
    );

    expect(await colunasDe(banco, 'Lembrete'), contains('AdiadoPara'));
    final linha = (await banco.query('Lembrete')).single;
    expect(linha['Titulo'], 'Pagar a luz');
    expect(linha['AdiadoPara'], isNull);
  });
}
