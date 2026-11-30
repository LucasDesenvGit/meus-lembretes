# 0007. Avisos por notificação local, com alarme exato e o flutter_local_notifications

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md), [0003](0003-sqlite-no-aparelho-com-esquema-idempotente.md)

## Contexto

O lembrete tem de tocar na hora marcada, com o app fechado, sem servidor e sem internet (ADR 0002), com os botões Concluir e Adiar na própria notificação (#8, protótipo da #3). No Android, só o `AlarmManager` acorda o app na hora exata; desde o Android 12 isso pede permissão, e desde o 14 a `SCHEDULE_EXACT_ALARM` vem negada para app novo. Alarmes agendados somem quando o celular reinicia.

## Alternativas consideradas

- **Código Kotlin próprio (`AlarmManager` + `NotificationManager` + canal de plataforma):** controle total; mas é a maior parte do trabalho em Kotlin (reinício, botões, isolate de segundo plano), sem testes no `flutter test`.
- **`awesome_notifications`:** muitos recursos; mas é bem maior, com um modelo próprio, e a manutenção depende de uma pessoa só.
- **`android_alarm_manager_plus` com notificação própria:** separa alarme e notificação; mas são dois plugins e o mesmo trabalho de juntar os dois.
- **`flutter_local_notifications`:** o plugin de notificação local mais usado do Flutter; agenda com alarme exato, reagenda sozinho depois de reiniciar ou atualizar o app, e tem botões que rodam num isolate de segundo plano.

## Decisão

Usamos o **`flutter_local_notifications`**, com o **alarme exato** (`exactAllowWhileIdle`) e a permissão **`USE_EXACT_ALARM`** (mais `SCHEDULE_EXACT_ALARM` só até o Android 12). O app agenda pelo **instante em UTC**, calculado da hora de parede, e **refaz todos os avisos** a cada mudança no banco e quando volta para a frente; por isso não precisa do `flutter_timezone`.

## Consequências

- **Positivas:**
  - aviso na hora, com o app fechado e depois de reiniciar o celular;
  - Concluir e Adiar funcionam sem abrir o app;
  - um lugar só decide o que avisar (`planoDeAvisos`, função pura testada), e o banco é a fonte: o "Adiar" grava a coluna `AdiadoPara`, para o reagendamento não apagar o adiamento.
- **Negativas:**
  - `USE_EXACT_ALARM` é aceita pelo Google Play só em app de alarme ou de agenda; publicar lá pede revisão (hoje o app sai pelo GitHub, #11);
  - o plugin pede `compileSdk` 37 e *desugaring* no Gradle, e guarda os avisos agendados nas preferências do app para reagendar depois de reiniciar (está no `docs/DADOS-PESSOAIS.md`);
  - alguns fabricantes (Xiaomi, Huawei) matam app em segundo plano e podem atrasar o aviso; é do aparelho, e o app não resolve;
  - refazer todos os avisos a cada mudança custa um pouco: por isso o plano tem um teto de 100;
  - sem o fuso do celular, o aviso agendado antes de uma troca de fuso toca no instante antigo até o app ser aberto de novo;
  - o lembrete do dia todo avisa às 9h (*julgamento próprio*; um ajuste em Ajustes pode vir depois).
- **Na prática:**
  - as regras ficam em `lib/lembretes/plano_de_avisos.dart`; o plugin, só em `lib/plataforma/notificacoes/avisos.dart`;
  - o ícone `ic_notificacao` está no `res/raw/keep.xml`: sem isso, o release o apaga e o aviso falha calado;
  - a função dos botões com o app fechado (`responderEmSegundoPlano`) roda num isolate à parte: abre o próprio banco e chama `DartPluginRegistrant.ensureInitialized()`;
  - nos testes, o `AndroidFalso` (`test/apoio/`) faz o papel do Android no canal do plugin; o que só o celular mostra (tocar na hora, reiniciar, os botões com o app fechado) é conferido no aparelho.
