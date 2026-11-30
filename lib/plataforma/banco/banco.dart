import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

/// O arquivo do banco, no armazenamento privado do app (docs/DADOS-PESSOAIS.md).
const nomeDoArquivo = 'meus_lembretes.db';

/// Uma coluna que entrou depois que a tabela já existia (docs/BANCO-DE-DADOS.md).
typedef ColunaNova = ({String tabela, String coluna, String definicao});

/// As colunas novas, na ordem em que entraram. Cada uma também está na
/// CREATE TABLE do `banco/01-estrutura.sql`, para quem instala do zero.
const colunasNovas = <ColunaNova>[
  // #8: o "Adiar 10 min" da notificação.
  (tabela: 'Lembrete', coluna: 'AdiadoPara', definicao: 'TEXT'),
  // #9: a repetição.
  (tabela: 'Lembrete', coluna: 'Repeticao', definicao: 'TEXT'),
  // #38: a vez feita de um que se repete aponta para ele, para desmarcar.
  (tabela: 'Lembrete', coluna: 'Origem', definicao: 'INTEGER'),
];

/// Abre o banco e aplica o esquema, toda vez que o app abre (#5, ADR 0003).
/// Os testes passam a [fabrica] do `sqflite_common_ffi` e um banco em memória.
Future<Database> abrirBanco({DatabaseFactory? fabrica, String? caminho}) async {
  final fabricaUsada = fabrica ?? databaseFactory;
  final arquivo =
      caminho ?? '${await fabricaUsada.getDatabasesPath()}/$nomeDoArquivo';
  final banco = await fabricaUsada.openDatabase(arquivo);
  await aplicarEsquema(
    banco,
    await rootBundle.loadString('banco/01-estrutura.sql'),
  );
  return banco;
}

/// Roda o [sql] do esquema e acrescenta as [colunas] que faltam, numa
/// transação só: ou o banco chega ao esquema inteiro, ou nada muda.
Future<void> aplicarEsquema(
  Database banco,
  String sql, {
  List<ColunaNova> colunas = colunasNovas,
}) async {
  await banco.transaction((transacao) async {
    for (final comando in comandosDoEsquema(sql)) {
      await transacao.execute(comando);
    }
    for (final coluna in colunas) {
      await adicionarColunaSeAusente(transacao, coluna);
    }
  });
}

/// Os comandos do [sql], sem os comentários `--`, separados pelo `;`.
List<String> comandosDoEsquema(String sql) {
  final semComentarios = sql
      .split('\n')
      .map((linha) {
        final inicio = linha.indexOf('--');
        return inicio < 0 ? linha : linha.substring(0, inicio);
      })
      .join('\n');
  return semComentarios
      .split(';')
      .map((comando) => comando.trim())
      .where((comando) => comando.isNotEmpty)
      .toList();
}

/// Acrescenta a [coluna] se a tabela ainda não a tem; se tem, não faz nada.
/// Tabela e coluna vêm da lista [colunasNovas], escrita no código, nunca de
/// texto do usuário: por isso entram no SQL sem `?` (nome não aceita `?`).
Future<void> adicionarColunaSeAusente(
  DatabaseExecutor banco,
  ColunaNova coluna,
) async {
  final existentes = await banco.rawQuery(
    'PRAGMA table_info(${coluna.tabela})',
  );
  if (existentes.any((linha) => linha['name'] == coluna.coluna)) return;
  await banco.execute(
    'ALTER TABLE ${coluna.tabela} ADD COLUMN ${coluna.coluna} ${coluna.definicao}',
  );
}
