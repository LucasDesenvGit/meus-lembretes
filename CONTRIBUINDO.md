# Como contribuir

Projeto pessoal, com o mesmo fluxo de trabalho do [financas-local](https://github.com/LucasDesenvGit/financas-local).

## Branches

| Branch | Para quê | Regras |
|---|---|---|
| `main` | O que está publicado (o `.apk` do último Release) | Protegida: só recebe merge por PR vindo de `develop` ou `hotfix/*` |
| `develop` | O que está pronto para a próxima versão (**branch padrão**) | Protegida: recebe merge por PR das branches de trabalho |
| `feature/<assunto>` | Funcionalidade nova | Sai de `develop`, volta para `develop` |
| `fix/<assunto>` | Correção sem urgência | Sai de `develop`, volta para `develop` |
| `docs/<assunto>` | Só documentação | Sai de `develop`, volta para `develop` |
| `hotfix/<assunto>` | Correção urgente do publicado | Sai de `main`, volta para `main` **e** `develop` |

O dia a dia, com a branch criada pela issue:

```bash
git switch develop && git pull
gh issue edit <N> --add-assignee @me --add-label "em progresso"
gh issue develop <N> --base develop --name feature/<assunto> --checkout
# ... trabalho e commits; em feat e fix, um arquivo em changelog.d/ ...
git push
gh pr create --base develop --fill    # na descrição: Closes #<N>
```

- **`Closes #N` na descrição:** liga o PR à issue e a fecha no merge para o `develop`.
- **Não há issue?** Crie uma antes, no nome de quem pediu (`gh issue create --assignee @me`).
- **Épicos e as histórias deles ficam sem ninguém atribuído;** só a história que alguém pega vai para o nome dessa pessoa.
- **Dependência entre issues vai no GitHub** (painel *Relationships*), além do "Depende de: #N" no texto. O `<id>` é o id numérico, não o número:

```bash
gh api repos/LucasDesenvGit/meus-lembretes/issues/<N> -q .id                                                    # o id de uma issue
gh api -X POST repos/LucasDesenvGit/meus-lembretes/issues/<bloqueada>/dependencies/blocked_by -F issue_id=<id>   # bloqueada por
gh api -X POST repos/LucasDesenvGit/meus-lembretes/issues/<épico>/sub_issues -F sub_issue_id=<id>                # ligar ao épico
```

Só dependência real bloqueia ("de preferência antes" não). Ligar ao épico não substitui o *blocked by*.

**Etiquetas:** o tipo (`melhoria`, `bug`, `chore`, `spike`), a prioridade (`prioridade: alta|média|baixa`), o épico (`épico: Primeira versão`), `em progresso` e `design` (visual que precisa da aprovação do autor antes de implementar).

## Versão e CHANGELOG ([ADR 0004](docs/adr/0004-versao-na-publicacao-e-changelog-um-arquivo-por-pr.md))

**Nenhum PR sobe a versão.** Ela muda só na publicação, no `pubspec.yaml`, pelo tipo dos PRs desde a última: algum `feat` sobe o número do meio (0.2.0 → 0.3.0); só `fix` e o resto, o último (0.2.0 → 0.2.1). O número de build do Android (`versionCode`) sai da contagem de commits, na CI. Por isso o **título do PR no tipo certo** importa.

**CHANGELOG:** um arquivo por PR em `changelog.d/<nome-da-branch>.md`, obrigatório em `feat` e `fix` (formato em [`changelog.d/LEIA-ME.md`](changelog.d/LEIA-ME.md)). O `CHANGELOG.md` é montado na publicação; não mexa nele.

## Mensagens de commit

[Conventional Commits](https://www.conventionalcommits.org/pt-br/), em português:

```
<tipo>(<escopo opcional>): <resumo no imperativo, até ~70 caracteres>

<corpo opcional explicando o porquê>
```

Tipos: `feat`, `fix`, `refactor`, `perf`, `docs`, `style`, `test`, `build`, `ci`, `chore`. Escopos: `lembretes`, `agenda`, `notificacoes`, `banco`, `tema`, `scripts`.

- `feat(lembretes): concluir um lembrete com um toque na tela Hoje`
- `fix(notificacoes): reagendar os avisos depois que o celular reinicia`
- `feat(banco)!: coluna Lembrete.Repeticao` (o `!` marca que a estrutura do banco mudou; o app aplica o esquema sozinho ao abrir)

Mudança só de CI vai num PR `ci:`, sem produto junto.

## O que a CI roda

O workflow **CI** (`.github/workflows/ci.yml`) roda em todo PR e push, com a mesma versão do Flutter de quem desenvolve:

| Passo | O que confere |
|---|---|
| `dart format --set-exit-if-changed .` | formatação |
| `flutter analyze` | análise estática, sem nenhum aviso |
| `flutter test` | todos os testes |
| `flutter build apk --debug` | o app compila para o Android |
| **build** | junta os resultados; é o check obrigatório do `develop` e da `main` |

O Gradle fica em cache pelo `cache: gradle` da `setup-java` ([ADR 0006](docs/adr/0006-cache-do-gradle-na-ci-pela-setup-java.md)). Falha estranha no Gradle depois de mexer nele? `gh cache delete --all` e rode de novo.

## Testes

**Toda regra nasce com teste**, como na ADR 0051 do financas-local. Tudo roda com `flutter test`, no computador, sem celular nem emulador:

| O quê | Como | Onde |
|---|---|---|
| Regra (próxima repetição, agrupar por dia, texto de data) | função pura, teste em tabela, sem widget | `test/<assunto>/` |
| Banco | SQLite real em memória, pelo `sqflite_common_ffi` | `test/<assunto>/` e `test/plataforma/` |
| Tela | `testWidgets`: o comportamento, o texto e as diretrizes de acessibilidade (`meetsGuideline`) | `test/<assunto>/` |
| Tema | contraste das cores (WCAG 1.4.3) | `test/plataforma/` |

- Bug corrigido ganha um teste que falha antes da correção.
- Hora atual nunca vem de `DateTime.now()` dentro da regra: a regra recebe o "agora" como parâmetro, e o teste passa uma data fixa.
- Nada de `Future.delayed` para esperar: `tester.pump`/`pumpAndSettle`.
- O que só um celular de verdade mostra (notificação na hora, teclado, reiniciar o aparelho) vai escrito no PR como "conferido no celular" ou "não conferido".

## Checklist do pull request

O modelo do PR (`.github/pull_request_template.md`) traz a lista. Em resumo: título no tipo certo, `changelog.d/` em `feat` e `fix`, formato, análise e testes limpos, ADR quando a mudança pede, `docs/UI-UX.md` seguido nas telas, `docs/DADOS-PESSOAIS.md` em dia e nenhum segredo no commit.

## Claude Code no projeto

O `CLAUDE.md` traz as regras de toda sessão. A skill `flutter-no-projeto` (`.claude/skills/`) é o roteiro de todo trabalho no app: tela, regra, banco e revisão.
