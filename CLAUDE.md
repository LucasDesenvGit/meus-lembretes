# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**O que fica aqui:** o que vale em qualquer tarefa. O que é de um assunto só está no lugar dele (`CONTRIBUINDO.md`, `docs/` ou uma skill), com uma linha aqui dizendo quando ler. Regra nova segue o mesmo critério. O jeito de trabalhar veio do [financas-local](https://github.com/LucasDesenvGit/financas-local), adaptado a um app de celular.

## Idioma

**Responda sempre em português do Brasil**: respostas, perguntas, resumos de fim de tarefa, descrições de PR e de issue, mensagens de commit e comentários no código. Vale também quando o conteúdo técnico (log, erro, documentação) vier em inglês. Nomes de comandos, arquivos e APIs ficam como são.

## Simples e enxuto

É um app de celular, de uma pessoa só, sem servidor: o que não se paga nesse tamanho não entra. Detalhe em [docs/SIMPLICIDADE.md](docs/SIMPLICIDADE.md).
- **Código:** abstração, camada, pacote do pub, dependência ou check de CI novo só com um segundo uso real ou uma falha medida. Antes de criar, procure o que já existe e reuse.
- **Texto:** frase curta, cada regra num lugar só (nos outros, um link), sem a história da implementação (isso fica no git e no PR). Limites: ADR até ~1,5 mil palavras; README de pasta de 10 a 20 linhas; entrada do CHANGELOG até ~60 palavras.
- **Na dúvida, o menor:** prefira a mudança que tira linhas, arquivos ou passos.

## O que é o projeto

App Android de lembretes e tarefas, em **Flutter (Dart)**, com o banco **SQLite no próprio aparelho** e o aviso por **notificação local agendada**. Sem servidor, sem login e sem saída de rede ([ADR 0002](docs/adr/0002-app-flutter-so-android-sem-servidor.md)). O projeto Flutter fica na raiz do repositório. O porquê das decisões está nas [ADRs](docs/adr/README.md); as partes e as pastas, em [docs/ARQUITETURA.md](docs/ARQUITETURA.md). O andamento está no [épico #1](https://github.com/LucasDesenvGit/meus-lembretes/issues/1).

## Comandos

```bash
flutter pub get                       # dependências
dart format --set-exit-if-changed .   # formatação (a CI confere)
flutter analyze                       # análise estática, sem nenhum aviso
flutter test                          # testes: funções puras, banco no SQLite real e widgets
flutter run                           # roda no celular ligado pelo USB (adb) ou no emulador
flutter build apk --release           # o .apk para instalar
```

As ferramentas desta máquina ficam no `D:\ferramentas` (Flutter, Android SDK, caches do Gradle e do pub), porque o `C:` está quase cheio. O que a CI roda e os testes: [CONTRIBUINDO.md](CONTRIBUINDO.md#o-que-a-ci-roda).

## Testes

**Toda regra nasce com teste**, e bug corrigido ganha um teste que falha antes da correção. Cálculo (próxima repetição, agrupar por dia, textos de data) em função pura, testada em tabela sem widget; banco no SQLite real (`sqflite_common_ffi`); tela com `testWidgets`, incluindo as diretrizes de acessibilidade do Flutter (`meetsGuideline`). Detalhes em [CONTRIBUINDO.md, "Testes"](CONTRIBUINDO.md#testes).

## Arquitetura (detalhes em docs/ARQUITETURA.md)

- **Uma pasta por assunto** em `lib/<assunto>/` (ex.: `lib/lembretes/`), com o modelo, o repositório, as regras e as telas dele; o que é de todos fica em `lib/plataforma/` (banco, notificações, tema) e `lib/compartilhado/` (widgets padrão).
- **Tela grande:** a tela guarda o estado e fala com o repositório; os widgets de apresentação só recebem dados e avisam por callback; a regra vai para funções puras em `<assunto>/<regra>.dart`.
- **Estado** com o que o Flutter já tem (`ChangeNotifier`, `ValueNotifier`, `ListenableBuilder`); navegação pelo `Navigator`. Pacote de estado ou de rotas pede ADR.
- **Material pelo `package:material_ui/material_ui.dart`**: no Flutter 3.50 ele saiu do SDK para um pacote próprio.
- **A skill `flutter-no-projeto`** (`.claude/skills/`) é o roteiro de todo trabalho no app: tela, regra, banco e revisão.

## Banco (SQLite, sem migrations)

- `banco/01-estrutura.sql` é idempotente (`CREATE TABLE/INDEX IF NOT EXISTS`, tabela nova no fim) e é aplicado toda vez que o app abre ([ADR 0003](docs/adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)). Nunca apagar nem renomear coluna em uso.
- **Coluna nova numa tabela existente:** na `CREATE TABLE` e uma linha na lista `colunasNovas` (`lib/plataforma/banco/banco.dart`), que a acrescenta com `adicionarColunaSeAusente` em quem já tem o banco.
- Consultas **só parametrizadas** (`?`), nunca SQL montado com texto do usuário.
- **Data e hora** em `TEXT` ISO 8601, na hora local de parede (`2026-11-28T08:00`), nunca o instante em UTC: o lembrete das 8h continua às 8h se o fuso mudar.
- **Mudou a estrutura:** o SQL, a lista de colunas, o diagrama de [docs/BANCO-DE-DADOS.md](docs/BANCO-DE-DADOS.md) e `feat(banco)!:` no commit. Dado pessoal novo entra em [docs/DADOS-PESSOAIS.md](docs/DADOS-PESSOAIS.md) no mesmo PR.

## Decisões de arquitetura (ADRs) — obrigatório

As decisões ficam em `docs/adr/` (índice e critérios em [docs/adr/README.md](docs/adr/README.md), modelo em `0000-modelo.md`). **Antes de implementar** uma mudança que adicione ou troque dependência (pacote do pub, plugin) ou integração, mude o banco além de uma tabela ou coluna rotineira, mexa em permissão do Android, segurança, publicação ou CI, ou crie ou quebre um padrão de código:

1. Leia o índice e as ADRs do assunto. Se a mudança contraria uma ADR **Aceita**, avise o usuário antes de seguir.
2. **Já existe ADR do assunto:** atualize-a se só detalha a mesma decisão; se a decisão mudou, crie uma nova e marque a antiga como `Substituída por NNNN`. Nunca apague ADR.
3. **Não existe:** crie `docs/adr/NNNN-titulo-em-kebab-case.md` a partir do modelo, com alternativas e consequências negativas; marque como *inferido* o que o usuário não confirmou.
4. Atualize o índice e, se mudar o estado atual, o `docs/ARQUITETURA.md`.
5. A ADR vai no mesmo PR da mudança. No fim, diga qual ADR foi criada ou atualizada (ou por que não precisou).

Não precisa de ADR: bugfix, refatoração local, ajuste visual, tela que só segue os padrões já registrados.

## Convenções de código

- **Nomes em português** em todo o código (`Lembrete`, `RepositorioLembretes`, `TelaHoje`, `proximaOcorrencia`), seguindo o guia de estilo do Dart (classes em `UpperCamelCase`, arquivos em `snake_case`).
- `dart format` e `flutter analyze` sem aviso nenhum (regras do `flutter_lints`).
- Comentário em português; o da classe diz a issue, a ADR e o princípio de UI/UX que ela segue (`/// #7: grupos por dia (Shneiderman: overview first).`).
- Nada de segredo, chave de assinatura (`*.jks`, `key.properties`) ou banco (`*.db`) no repositório.

## UI/UX

**Mexeu em tela, navegação, notificação, formulário ou texto que o usuário vê? Leia [docs/UI-UX.md](docs/UI-UX.md) antes de propor, revisar ou implementar:** as referências (Nielsen, Shneiderman, WCAG 2.2, Material 3, guias do Android) e os padrões já adotados. Cite o princípio que sustenta cada decisão, separe o que vem das fontes do que é julgamento próprio e diga quando algo não foi conferido num celular de verdade. **Dúvida de visual (cor, tamanho, posição, ícone) se pergunta ao autor antes de implementar**, com opções numeradas e um exemplo visual.

## Git / commits

Conventional Commits em português (fluxo e comandos em [CONTRIBUINDO.md](CONTRIBUINDO.md)). Escopos: `lembretes`, `agenda`, `notificacoes`, `banco`, `tema`, `scripts`. `main` e `develop` são protegidas; trabalho novo parte do `develop` em `feature/<assunto>`, `fix/<assunto>` ou `docs/<assunto>`.

- **Versão:** nenhum PR a sobe; ela muda só na publicação ([ADR 0004](docs/adr/0004-versao-na-publicacao-e-changelog-um-arquivo-por-pr.md)). O título do PR no tipo certo diz quanto ela sobe.
- **CHANGELOG:** um arquivo por PR em `changelog.d/<nome-da-branch>.md` (formato em `changelog.d/LEIA-ME.md`), obrigatório em `feat` e `fix`. Não mexa no `CHANGELOG.md`.
- **Issues:** todo PR para o `develop` leva `Closes #N`. Branch criada pela issue (`gh issue develop <N> --base develop --name feature/<assunto> --checkout`). Ao começar, atribuir a quem pediu e pôr "em progresso"; ao fechar, tirar a etiqueta. **O épico e as histórias dele não são atribuídos a ninguém**; só a história que alguém pega vai para o nome dessa pessoa.
- **Dependência entre issues vai no GitHub** (*blocked by*, comando em [CONTRIBUINDO.md](CONTRIBUINDO.md#branches)), além do "Depende de: #N" no texto.
- **Não faça merge de PR:** quem faz o merge é o autor.

## Segurança e privacidade

Os lembretes são dados pessoais e **não saem do celular**: a versão de release não tem a permissão `INTERNET` e o backup automático do Android fica desligado ([ADR 0003](docs/adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)). Permissão nova do Android, saída de rede ou lugar novo onde o dado é gravado pede ADR e atualiza o [docs/DADOS-PESSOAIS.md](docs/DADOS-PESSOAIS.md) no mesmo PR. Como avisar de uma falha: [SECURITY.md](SECURITY.md).
