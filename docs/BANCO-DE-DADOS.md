# Banco de dados

Um SQLite dentro do armazenamento privado do app, sem migrations ([ADR 0003](adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)).

## Como o esquema é aplicado

1. Toda vez que o app abre, `abrirBanco` (`lib/plataforma/banco/banco.dart`) roda o `banco/01-estrutura.sql`, empacotado como asset. Tudo ali é `CREATE TABLE/INDEX IF NOT EXISTS`, então rodar de novo não muda nada.
2. Depois, a lista `colunasNovas` acrescenta, com `adicionarColunaSeAusente`, as colunas que entraram depois que a tabela já existia (confere no `PRAGMA table_info`).
3. Os dois passos vão numa transação só: se um comando falha, nada muda.

O app separa os comandos pelo `;` e tira os comentários `--`: não use `;` dentro de texto no SQL. Aplicar o esquema num banco com 500 lembretes leva menos de 1,5 ms no computador (#5).

## Mudar a estrutura

| Mudança | Onde |
|---|---|
| Tabela ou índice novo | no fim do `banco/01-estrutura.sql`, com `IF NOT EXISTS` |
| Coluna nova numa tabela que já existe | na `CREATE TABLE` (para quem instala do zero) **e** uma linha na lista `colunasNovas` (para quem já tem o banco) |
| Apagar ou renomear coluna em uso | não: deixe a velha, crie a nova e copie os dados num bloco de transição |

No mesmo PR: o diagrama abaixo, um teste no SQLite real e `feat(banco)!:` no commit. Dado pessoal novo entra em [DADOS-PESSOAIS.md](DADOS-PESSOAIS.md).

## Formato dos dados

- **Nomes:** tabelas e colunas em português, em `PascalCase` (`Lembrete`, `ConcluidoEm`), como no financas-local.
- **Data e hora:** `TEXT` ISO 8601 no relógio de parede, sem fuso: o dia como `2026-11-28`, a hora como `08:00` e um instante como `2026-11-28T08:00:15`. Nunca o instante em UTC. A conversão fica em `lib/lembretes/lembrete.dart`, que recusa dia ou hora que não existem.
- **Sim ou não:** `INTEGER` 0 ou 1.
- **Consultas:** só parametrizadas (`?`).

## Modelo

```mermaid
erDiagram
    Lembrete {
        INTEGER Id PK "AUTOINCREMENT: id excluído não volta"
        TEXT Titulo "obrigatório, não vazio"
        TEXT Nota "opcional"
        TEXT Data "AAAA-MM-DD; NULL: sem data"
        TEXT Hora "HH:MM; NULL: o dia todo; só com Data"
        TEXT ConcluidoEm "AAAA-MM-DDTHH:MM:SS; NULL: pendente"
        TEXT AdiadoPara "AAAA-MM-DDTHH:MM:SS; o Adiar da notificação (#8)"
        TEXT Repeticao "dia, semana:1,3, mes:31 ou ano:02-29 (#9)"
        INTEGER Origem "na vez feita de um que se repete: o Id dele (#38)"
        TEXT CriadoEm "AAAA-MM-DDTHH:MM:SS"
    }
```

| Tabela | O que guarda | Quem lê e grava |
|---|---|---|
| `Lembrete` | cada lembrete ou tarefa, pendente ou feito | `RepositorioLembretes` (`lib/lembretes/repositorio_lembretes.dart`) |

O banco também recusa título vazio e hora sem data (`CHECK`), além da conferência no Dart.

**A vez feita de um que se repete (#9, #38).** Concluir um lembrete que se repete grava uma cópia feita, com a `Data` daquela vez, sem `Repeticao` e com a `Origem` no `Id` do original, e o original passa para a próxima vez. Desmarcar a cópia apaga a cópia e traz o original de volta para a `Data` dela. Se o original foi excluído ou deixou de repetir, a cópia reabre sozinha, sem `Origem`. Não há chave estrangeira: o repositório confere se o original existe.
