# Registros de decisão de arquitetura (ADRs)

Cada ADR registra **uma** decisão técnica que afeta a forma do app: o problema, as alternativas, o que foi escolhido e o custo dessa escolha. Assim, quem chegar depois (inclusive o Claude Code) entende **por que** o código é como é antes de mudar.

## Quando escrever uma ADR

Quando a mudança:
- adiciona ou troca uma **dependência** (pacote do pub, plugin) ou integração;
- muda o **banco** além de uma tabela ou coluna rotineira (motor, estratégia de esquema, forma de guardar um tipo de dado);
- mexe em **permissão do Android**, privacidade ou segurança;
- muda a **publicação** ou a **CI**;
- cria ou quebra um **padrão de código** que vale para o projeto todo.

Não precisa: correção de bug, refatoração local, ajuste visual, tela que só segue os padrões já registrados.

## Como escrever

1. Copie [0000-modelo.md](0000-modelo.md) para `NNNN-titulo-em-kebab-case.md`, com o próximo número livre.
2. Preencha contexto, alternativas, decisão e consequências: **as negativas são obrigatórias**.
3. Adicione a linha no índice abaixo e inclua a ADR no mesmo PR da mudança.

## Ciclo de vida

| Status | Significado |
|---|---|
| Proposta | Em discussão (PR aberto). |
| Aceita | Vale para o código atual. |
| Substituída por NNNN | Trocada por outra. A antiga **não é apagada**: muda o status e aponta para a nova. |
| Descontinuada | Deixou de valer sem substituta. |

Uma ADR aceita só é editada para correções ou detalhes da mesma decisão. Se a decisão mudou, crie uma nova.

## Índice

| ADR | Título | Status |
|---|---|---|
| [0001](0001-registrar-decisoes-em-adrs.md) | Registrar decisões de arquitetura em ADRs | Aceita |
| [0002](0002-app-flutter-so-android-sem-servidor.md) | App em Flutter, só para Android, sem servidor | Aceita |
| [0003](0003-sqlite-no-aparelho-com-esquema-idempotente.md) | SQLite no aparelho, com esquema idempotente e sem migrations | Aceita |
| [0004](0004-versao-na-publicacao-e-changelog-um-arquivo-por-pr.md) | Versão escolhida na publicação e changelog com um arquivo por PR | Aceita |
| [0005](0005-fonte-plus-jakarta-sans-empacotada-no-app.md) | Fonte Plus Jakarta Sans empacotada no app | Aceita |
| [0006](0006-cache-do-gradle-na-ci-pela-setup-java.md) | Cache do Gradle na CI pela setup-java, sem a setup-gradle | Aceita |
| [0007](0007-avisos-por-notificacao-local-com-alarme-exato.md) | Avisos por notificação local, com alarme exato e o flutter_local_notifications | Aceita |
| [0008](0008-copia-de-seguranca-pelo-seletor-de-arquivos.md) | Cópia de segurança: o arquivo do banco, pelo seletor de arquivos do Android | Aceita |
| [0009](0009-voz-pelo-reconhecimento-do-android-com-speech-to-text.md) | Lembrete falado: a voz pelo reconhecimento do Android, com o speech_to_text e só o microfone | Aceita |
| [0010](0010-apk-assinado-pela-ci-e-publicado-no-release.md) | O .apk assinado pela CI, com a chave nos segredos, e publicado no Release | Aceita |
