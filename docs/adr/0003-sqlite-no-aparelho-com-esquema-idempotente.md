# 0003. SQLite no aparelho, com esquema idempotente e sem migrations

- **Status:** Aceita
- **Data:** 2026-11-28
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md)

## Contexto

O autor pediu SQLite, "para ser bem levinho". No financas-local, o esquema é um script SQL idempotente aplicado sempre que o site inicia, sem migrations (a ADR 0003 de lá), e esse jeito já se pagou. Os lembretes são dados pessoais e não devem sair do celular sem a pessoa pedir.

## Alternativas consideradas

- **`sqflite` com migrations por versão (`onUpgrade`)**: o padrão do pacote; mas cada mudança vira um passo numerado que precisa rodar na ordem, e um passo esquecido quebra quem pulou versões.
- **`drift`**: consultas com tipo conferido e migrations ajudadas; mas traz geração de código (`build_runner`), mais dependências e um jeito novo de escrever SQL.
- **Isar, Hive ou ObjectBox**: rápidos e sem SQL; mas não são SQLite (o pedido do autor) e alguns têm manutenção incerta.
- **`sqflite` com o esquema num script idempotente**: o mesmo jeito do financas-local.

## Decisão

Usamos o **`sqflite`** com o esquema em **`banco/01-estrutura.sql`**, empacotado como asset e aplicado toda vez que o app abre (`CREATE TABLE/INDEX IF NOT EXISTS`), mais uma lista de colunas novas (`colunasNovas`, acrescentadas por `adicionarColunaSeAusente`) para as que entram depois. Não há migrations.

## Consequências

- **Positivas:** um lugar só para ler a estrutura; qualquer versão do app chega ao esquema atual, saindo de qualquer outra; o mesmo jeito do financas-local.
- **Negativas:**
  - apagar ou renomear coluna não tem caminho automático: a coluna velha fica, e a mudança pede um bloco de transição;
  - o SQL não tem tipo conferido no Dart: o repositório converte à mão, e o teste no SQLite real é o que segura;
  - aplicar o script a cada abertura custa alguns milissegundos (medir na #5).
- **Privacidade (*inferido*, a confirmar com o autor):** o **backup automático do Android fica desligado** (`android:allowBackup="false"`), para o banco não ir sozinho para o Google Drive. O custo: trocar de celular perde os lembretes até a cópia de segurança da #12 existir.
- **Na prática:**
  - consultas só parametrizadas (`?`), só no repositório do assunto;
  - data e hora em `TEXT` ISO 8601 na hora local de parede (`2026-11-28T08:00`), nunca o instante em UTC: o lembrete das 8h continua às 8h se o fuso mudar;
  - testes no SQLite real em memória, pelo `sqflite_common_ffi`;
  - o passo a passo para mudar a estrutura está no [docs/BANCO-DE-DADOS.md](../BANCO-DE-DADOS.md).
