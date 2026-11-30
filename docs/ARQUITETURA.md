# Arquitetura

O estado atual do app. O porquê de cada escolha está nas [ADRs](adr/README.md); aqui fica o que existe e onde.

## Contexto

```mermaid
flowchart LR
    voce(["Você"])
    subgraph cel["Celular Android"]
        app["Meus Lembretes"]
        and["Android<br/>AlarmManager e notificações"]
    end
    voce -->|"toques"| app
    app -->|"agenda o aviso"| and
    and -->|"notificação na hora;<br/>Concluir e Adiar"| app
```

Não há servidor nem saída de rede ([ADR 0002](adr/0002-app-flutter-so-android-sem-servidor.md)). O único "lado de fora" é o próprio Android: o alarme que acorda o app na hora e a notificação.

## Por dentro do app

```mermaid
flowchart TB
    telas["Telas<br/>lib/&lt;assunto&gt;/telas"]
    regras["Regras (funções puras)<br/>lib/&lt;assunto&gt;/*.dart"]
    repo["Repositório<br/>lib/&lt;assunto&gt;/repositorio_*.dart"]
    banco["Banco<br/>lib/plataforma/banco"]
    notif["Notificações<br/>lib/plataforma/notificacoes"]
    sql[("SQLite<br/>banco/01-estrutura.sql")]
    telas --> regras
    telas --> repo
    repo --> banco --> sql
    telas --> notif
```

- **A tela** guarda o estado, chama o repositório e pede o agendamento do aviso; os widgets de apresentação só recebem dados e callbacks.
- **A regra** (próxima repetição, agrupar por dia, texto de data) é função pura: recebe o "agora" como parâmetro e não conhece Flutter nem banco.
- **O repositório** é o único que escreve SQL, sempre parametrizado.

## Pastas

| Pasta | O que tem |
|---|---|
| `lib/<assunto>/` | um assunto inteiro (ex.: `lembretes/`): modelo, repositório, regras e telas |
| `lib/plataforma/` | o que é de todos e fala com o Android: banco, notificações, tema, arquivos (cópia de segurança) e voz, cada plugin atrás de uma interface que o teste troca |
| `lib/compartilhado/` | widgets padrão usados por mais de uma tela |
| `test/` | os testes, com as mesmas pastas do `lib/` |
| `banco/` | o esquema do SQLite (`01-estrutura.sql`), empacotado no app como asset |
| `scripts/` | o de publicar uma versão e o das notas do Release ([ADR 0010](adr/0010-apk-assinado-pela-ci-e-publicado-no-release.md)) |
| `assets/` | o que vai dentro do app além do código: a fonte e a licença dela ([ADR 0005](adr/0005-fonte-plus-jakarta-sans-empacotada-no-app.md)) |
| `android/` | a casca Android que o Flutter gera: manifesto, permissões, ícone |
| `docs/` | esta documentação e as ADRs |
| `changelog.d/` | uma entrada de changelog por PR |

Pasta principal nova ganha um README de 10 a 20 linhas, apontando para cá em vez de repetir.

## Metas de desempenho

"Leve e rápido" é um requisito do autor. As metas abaixo são *propostas*, conferidas a partir da #11 (o primeiro `.apk` de release), num celular de verdade:

| Meta | Limite | Como medir |
|---|---|---|
| Tamanho do `.apk` (arm64) | até 20 MB (o esqueleto da #4 já tem 14,7 MB) | `flutter build apk --release --split-per-abi --analyze-size` |
| Abrir do zero até a lista aparecer | até 1 s | `adb shell am start -W` (o `TotalTime`) |
| Memória com 500 lembretes | até 120 MB | `adb shell dumpsys meminfo` |
| Aviso atrasado | até 1 min da hora marcada | conferido no celular, com o app fechado |
| Ler uma frase falada (#19) | até 5 ms | o teste do corpus em `test/lembretes/leitor_de_frase_test.dart` (hoje, menos de 0,1 ms) |

Mudança que mexe numa meta mede antes e depois no PR.
