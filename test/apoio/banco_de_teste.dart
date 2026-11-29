import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/plataforma/banco/banco.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Um banco SQLite de verdade, em memória, com o esquema do app aplicado pelo
/// mesmo caminho do celular (`abrirBanco`); fechado no fim do teste.
///
/// Usa a fábrica sem isolate, que responde na mesma linha de execução: assim
/// funciona também dentro do relógio falso do `testWidgets`. Chame fora do
/// corpo do `testWidgets` (no `setUp`), porque ler o esquema do asset é uma
/// leitura de arquivo de verdade.
Future<Database> bancoDeTeste() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final banco = await abrirBanco(
    fabrica: databaseFactoryFfiNoIsolate,
    caminho: inMemoryDatabasePath,
  );
  addTearDown(banco.close);
  return banco;
}
