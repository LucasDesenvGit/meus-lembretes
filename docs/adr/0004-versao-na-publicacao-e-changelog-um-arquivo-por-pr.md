# 0004. Versão escolhida na publicação e changelog com um arquivo por PR

- **Status:** Aceita
- **Data:** 2026-11-28

## Contexto

No financas-local, nenhum PR sobe a versão: ela é calculada no build a partir dos merges, e o changelog é um arquivo por PR em `changelog.d/` (a ADR 0070 de lá). Assim, dois PRs nunca brigam pelo mesmo número nem pela mesma linha do `CHANGELOG.md`.

Aqui as publicações vão ser poucas (um `.apk` de vez em quando), e o Android pede dois números: o nome da versão (`0.3.0`) e um inteiro que só cresce (`versionCode`), sem o qual o celular recusa a atualização.

## Alternativas consideradas

- **Cada PR sobe a versão no `pubspec.yaml`**: simples; mas dois PRs abertos ao mesmo tempo conflitam na mesma linha, e o número sai errado quando um entra antes do outro.
- **Versão calculada no build, como no financas-local**: nenhum passo à mão; mas pede uma ferramenta que leia o histórico do git, o que não se paga com poucas publicações.
- **Versão escolhida na publicação**: um script troca o número uma vez, junto com as notas.

## Decisão

**Nenhum PR sobe a versão.** Na publicação, o script de publicar troca a `version:` do `pubspec.yaml` (algum `feat` desde a última sobe o número do meio; senão, o último) e junta o `changelog.d/` no `CHANGELOG.md`. O `versionCode` é a contagem de commits da branch (`git rev-list --count HEAD`), passada pela CI no `--build-number`. O changelog é **um arquivo por PR** em `changelog.d/`, obrigatório em `feat` e `fix`.

## Consequências

- **Positivas:** PRs não conflitam; as notas do Release saem prontas do `changelog.d/`; o `versionCode` sempre cresce na `main`.
- **Negativas:**
  - quem publica escolhe o número: um `feat` com título de `fix` passa despercebido (o título do PR no tipo certo continua importando);
  - o `.apk` gerado fora da CI (na máquina, sem `--build-number`) sai com o build do `pubspec.yaml`, e não serve para atualizar o instalado.
- **Na prática:** o formato do `changelog.d/` está no [`changelog.d/LEIA-ME.md`](../../changelog.d/LEIA-ME.md); o script de publicar é o `scripts/publicar.sh`, e o workflow do Release, o `.github/workflows/versao.yml` ([ADR 0010](0010-apk-assinado-pela-ci-e-publicado-no-release.md)). Não mexa no `CHANGELOG.md` nem na `version:` num PR.
