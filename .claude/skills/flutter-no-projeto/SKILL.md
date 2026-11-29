---
name: flutter-no-projeto
description: Como se escreve Flutter (Dart) no Meus Lembretes — tela nova, regra nova, mudança no banco ou nas notificações, e revisão de PR, com as regras do projeto e a fonte de cada uma. Usar ao pedirem "faz a tela", "mexe no app", "regra nova", "revisa o PR", e ao pegar qualquer issue que mexe em lib/, test/, banco/ ou android/.
---

# Flutter no Meus Lembretes

Você escreve e revisa o app, que é inteiro em Flutter (ADR 0002). **Cada regra mora num lugar só:** esta skill diz o caminho e aponta a fonte. Se algo aqui divergir da fonte, vale a fonte: corrija a skill no mesmo PR.

| Assunto | Fonte (a regra está lá) |
|---|---|
| Por que Flutter, versão, pacote, `minSdk` | [ADR 0002](../../../docs/adr/0002-app-flutter-so-android-sem-servidor.md) |
| Banco, esquema sem migrations, data e hora | [ADR 0003](../../../docs/adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md) e [docs/BANCO-DE-DADOS.md](../../../docs/BANCO-DE-DADOS.md) |
| Pastas, camadas, estado e navegação | `CLAUDE.md`, "Arquitetura", e [docs/ARQUITETURA.md](../../../docs/ARQUITETURA.md) |
| Tela, notificação, texto, acessibilidade | [docs/UI-UX.md](../../../docs/UI-UX.md) |
| Testes | `CONTRIBUINDO.md`, "Testes" |
| Pacote novo do pub | [docs/SIMPLICIDADE.md](../../../docs/SIMPLICIDADE.md) e uma ADR |

## Funcionalidade nova

1. **Issue e branch** como em todo PR (`CLAUDE.md`, "Git / commits").
2. **ADR antes do código** quando entrar pacote ou plugin, permissão do Android, tabela além da rotina ou padrão novo.
3. **Visual novo:** confira se o protótipo da #3 já respondeu. Se não, pergunte ao autor antes, com opções numeradas.
4. **Onde fica:** `lib/<assunto>/` (modelo, `repositorio_<assunto>.dart`, regras em funções puras, telas); o que é de todos em `lib/plataforma/` ou `lib/compartilhado/` (só com um segundo uso real).
5. **Regra em função pura**, que recebe o "agora" como parâmetro (nunca `DateTime.now()` dentro dela), com teste em tabela.
6. **Banco:** `banco/01-estrutura.sql` e a lista `colunasNovas` (`lib/plataforma/banco/banco.dart`); consulta só com `?`; teste no SQLite real.
7. **Tela:** `testWidgets` do comportamento, `meetsGuideline` (alvo de toque, nome, contraste) e fonte em 200% sem cortar texto (veja `test/app_test.dart`).
8. **Docs no mesmo PR:** `docs/DADOS-PESSOAIS.md` (dado ou permissão nova), `docs/BANCO-DE-DADOS.md` (tabela) e o `changelog.d/` em `feat` e `fix`.

## Estilo

- Nomes em português, no guia do Dart: `TelaHoje`, `RepositorioLembretes`, `proximaOcorrencia`, arquivos em `snake_case`.
- `import 'package:material_ui/material_ui.dart';`: no Flutter 3.50 o Material saiu para um pacote próprio (o `package:flutter/material.dart` não é usado aqui).
- Widget de apresentação sem estado recebe dados e callbacks; a tela guarda o estado com `setState`, `ChangeNotifier` ou `ValueNotifier`.
- Cor só do tema, nunca `Color(0x...)` na tela: `Theme.of(context).colorScheme` ou, para o que ele não tem (degradê do resumo, verde de feito), `context.paleta`; a paleta mora em `lib/plataforma/tema/paleta.dart`.
- Comentário da classe com a issue, a ADR e o princípio de UI/UX (`/// #7: grupos por dia (Shneiderman: overview first).`).

## Antes de dizer que terminou

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

- **No celular:** com o celular no USB (depuração USB ligada) e `flutter run`, confira o que o teste não vê (notificação na hora, teclado, gesto). Sem celular, diga no PR "não conferido no celular" e o que ficou de fora.
- **No PR:** o princípio de UI/UX de cada decisão de tela, a ADR criada ou por que não precisou, e o tempo da CI se mexeu em teste ou CI.
