import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/plataforma/banco/banco.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Um banco SQLite de verdade, em memória, com o esquema do app aplicado pelo
/// mesmo caminho do celular (`abrirBanco`); fechado no fim do teste.
Future<Database> bancoDeTeste() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final banco = await abrirBanco(
    fabrica: databaseFactoryFfi,
    caminho: inMemoryDatabasePath,
  );
  addTearDown(banco.close);
  return banco;
}
