# changelog.d: uma entrada por PR

Cada PR `feat` e `fix` põe aqui **um arquivo novo**, `changelog.d/<nome-da-branch>.md` (a `/` vira `-`: `feature/tela-hoje` é `feature-tela-hoje.md`). Dois PRs, dois arquivos: nunca conflitam ([ADR 0004](../docs/adr/0004-versao-na-publicacao-e-changelog-um-arquivo-por-pr.md)). CI, testes, documentação e refatoração podem não ter.

## O formato

Um título de tipo, uma só vez cada, com pelo menos uma entrada: `### Funcionalidades`, `### Correções` ou `### Publicação e documentação`.

```markdown
### Funcionalidades
- **O que mudou, em poucas palavras** (#7). O que muda para quem usa, em uma ou duas frases.
  - Técnico: o que só importa para quem mexe no código (tabela, ADR), se importar.
```

- **Para quem usa, até ~60 palavras** por entrada, sem nome de tabela, classe ou ADR.
- **`  - Técnico: ...`** é opcional, numa linha só, recuada com dois espaços. As notas do Release a escondem; ela fica no `CHANGELOG.md`.
- **Sem versão** (`## [X.Y.Z]`): ela é escolhida na publicação. Não mexa no `CHANGELOG.md` nem na `version:` do `pubspec.yaml`.

## Na publicação

O `scripts/publicar.sh X.Y.Z` (passo a passo no `CONTRIBUINDO.md`, "Publicar uma versão") junta os arquivos numa seção `## [X.Y.Z] — data` do `CHANGELOG.md`, por tipo, apaga os arquivos, troca a `version:` do `pubspec.yaml` e faz o commit `chore: versão X.Y.Z`.
