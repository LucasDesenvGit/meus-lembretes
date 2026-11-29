Closes #<!-- número da issue -->

## O que muda

<!-- Resumo em 1-3 linhas. -->

## Tipo

- [ ] Funcionalidade (`feat`)
- [ ] Correção (`fix`)
- [ ] Refatoração / manutenção (`refactor`, `perf`, `chore`, `style`)
- [ ] Documentação (`docs`)
- [ ] CI (`ci`), sem mudança de produto junto
- [ ] Testes (`test`) ou build (`build`)

## Checklist

- [ ] Título no tipo certo: é ele que diz quanto a versão sobe na publicação (ADR 0004). Não mexa na `version:` do `pubspec.yaml` nem no `CHANGELOG.md`
- [ ] Em `feat` e `fix`, um arquivo `changelog.d/<nome-da-branch>.md` (modelo em `changelog.d/LEIA-ME.md`)
- [ ] `dart format --set-exit-if-changed .`, `flutter analyze` e `flutter test` limpos
- [ ] Regra nova com teste (função pura em tabela; banco no SQLite real; tela com `testWidgets` e `meetsGuideline`); bug corrigido com teste que falhava antes
- [ ] Mudou o banco? `CREATE TABLE/INDEX IF NOT EXISTS` no `banco/01-estrutura.sql`; coluna nova também na lista `adicionarColunaSeAusente`; diagrama do `docs/BANCO-DE-DADOS.md`; `feat(banco)!` no título
- [ ] Mudou tela, notificação ou texto? Segue o `docs/UI-UX.md`; o princípio de cada decisão está aqui; visual novo aprovado pelo autor
- [ ] Conferido num celular de verdade? Diga o que foi conferido, ou "não conferido no celular"
- [ ] Simples e enxuto (`docs/SIMPLICIDADE.md`): pacote, camada ou check novo tem um segundo uso real ou uma falha medida
- [ ] Decisão de arquitetura (pacote, plugin, permissão do Android, banco, CI, padrão de código)? ADR criada ou atualizada no mesmo PR, ou o motivo de não precisar
- [ ] Dado pessoal novo, permissão nova ou lugar novo onde o dado é gravado? `docs/DADOS-PESSOAIS.md` atualizado
- [ ] Consultas ao banco só parametrizadas (`?`)
- [ ] Nenhum segredo, chave de assinatura (`*.jks`, `key.properties`) ou banco (`*.db`) no commit
