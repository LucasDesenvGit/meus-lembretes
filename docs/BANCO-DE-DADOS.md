# Banco de dados

Um SQLite dentro do armazenamento privado do app, sem migrations ([ADR 0003](adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)).

## Como o esquema é aplicado

1. Toda vez que o app abre, ele roda o `banco/01-estrutura.sql` (empacotado como asset). Tudo ali é `CREATE TABLE/INDEX IF NOT EXISTS`, então rodar de novo não muda nada.
2. Depois, a lista `adicionarColunaSeAusente` do esquema acrescenta as colunas que entraram depois que a tabela já existia (confere no `PRAGMA table_info`).

## Mudar a estrutura

| Mudança | Onde |
|---|---|
| Tabela ou índice novo | no fim do `banco/01-estrutura.sql`, com `IF NOT EXISTS` |
| Coluna nova numa tabela que já existe | na `CREATE TABLE` (para quem instala do zero) **e** uma linha na lista `adicionarColunaSeAusente` (para quem já tem o banco) |
| Apagar ou renomear coluna em uso | não: deixe a velha, crie a nova e copie os dados num bloco de transição |

No mesmo PR: o diagrama abaixo, um teste no SQLite real e `feat(banco)!:` no commit. Dado pessoal novo entra em [DADOS-PESSOAIS.md](DADOS-PESSOAIS.md).

## Formato dos dados

- **Nomes:** tabelas e colunas em português, em `PascalCase` (`Lembrete`, `DataHora`), como no financas-local.
- **Data e hora:** `TEXT` ISO 8601 na hora local de parede (`2026-11-28T08:00`); só data, `2026-11-28`. Nunca o instante em UTC.
- **Sim ou não:** `INTEGER` 0 ou 1.
- **Consultas:** só parametrizadas (`?`).

## Modelo

As tabelas chegam com a [#5](https://github.com/LucasDesenvGit/meus-lembretes/issues/5), e o diagrama entra aqui no mesmo PR.
