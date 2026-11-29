import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../plataforma/banco/banco.dart';
import 'lembrete.dart';
import 'repositorio_lembretes.dart';

/// A cópia de segurança (#12, ADR 0008): o arquivo do banco, que a pessoa
/// guarda onde quiser e importa de volta. Nada sai do celular sozinho.

/// O nome do arquivo exportado: "meus-lembretes-2026-11-28.db".
String nomeDaCopia(DateTime agora) =>
    'meus-lembretes-${dataParaTexto(agora)}.db';

/// O arquivo do banco, pronto para guardar. Lido de uma vez: o banco de um
/// app de lembretes tem poucos KB.
Future<Uint8List> bytesDaCopia(Database banco) async {
  // Passa o que estiver no WAL para o arquivo principal (sem WAL, não faz nada).
  await banco.rawQuery('PRAGMA wal_checkpoint(FULL)');
  return File(banco.path).readAsBytesSync();
}

/// Os lembretes de uma cópia. Recusa (com [FormatException]) o que não for
/// uma cópia do app; uma cópia de uma versão antiga ganha as colunas novas
/// antes de ser lida (ADR 0003).
Future<List<Lembrete>> lembretesDaCopia(
  Uint8List bytes, {
  DatabaseFactory? fabrica,
}) async {
  const cabecalho = 'SQLite format 3\u0000';
  if (bytes.length < 100 ||
      String.fromCharCodes(bytes.sublist(0, 16)) != cabecalho) {
    throw const FormatException('não é um banco SQLite');
  }
  final fabricaUsada = fabrica ?? databaseFactory;
  final caminho = '${await fabricaUsada.getDatabasesPath()}/importacao.db';
  final arquivo = File(caminho)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes, flush: true);
  final copia = await fabricaUsada.openDatabase(
    caminho,
    options: OpenDatabaseOptions(singleInstance: false),
  );
  try {
    final tabela = await copia.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'Lembrete'",
    );
    if (tabela.isEmpty) {
      throw const FormatException('não é uma cópia do Meus Lembretes');
    }
    await aplicarEsquema(
      copia,
      await rootBundle.loadString('banco/01-estrutura.sql'),
    );
    return await RepositorioLembretes(copia).todos();
  } on DatabaseException {
    throw const FormatException('cópia estragada');
  } finally {
    await copia.close();
    if (arquivo.existsSync()) arquivo.deleteSync();
  }
}
