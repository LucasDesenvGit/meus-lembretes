# 0009. Lembrete falado: a voz pelo reconhecimento do Android, com o speech_to_text e só o microfone

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md), [0007](0007-avisos-por-notificacao-local-com-alarme-exato.md)

## Contexto

O épico #19 quer criar o lembrete falando ("me lembra de pagar a luz sexta às nove"). A frase é lida no celular, em Dart puro, pelo leitor da #23 (`lib/lembretes/leitor_de_frase.dart`). Falta transformar a voz em texto, sem servidor próprio e sem a permissão `INTERNET` no `.apk` (ADR 0002), e sem pesar no app (meta de 20 MB no arm64).

## Alternativas consideradas

- **Mandar o áudio para a API do Claude:** entende frases soltas melhor que regras; mas tem custo por uso, pede internet e um servidor ou uma chave no app, contra a ADR 0002. O autor descartou em 29/11/2026.
- **Um modelo de voz dentro do app (Vosk, Whisper):** funciona sem internet e sem Google; mas soma de 40 MB a 150 MB ao `.apk`, contra "leve e rápido".
- **O quadro de voz do Google (`RecognizerIntent`), por código Kotlin nosso:** sem pacote; mas abre uma janela de fora do app, sem o texto aparecendo dentro da nossa folha, e é código de plataforma para manter.
- **O pacote `speech_to_text`:** usa o mesmo reconhecimento do Android por trás, com o texto chegando enquanto a pessoa fala, dentro da nossa tela. O autor escolheu em 29/11/2026.

## Decisão

Usamos o **`speech_to_text`**, com:
- o idioma `pt_BR`;
- a opção `androidNoBluetooth`, para não pedir a permissão de Bluetooth;
- só a permissão **`RECORD_AUDIO`** no manifesto. O README do pacote manda pôr também a `INTERNET` e as de Bluetooth. Não pomos: o reconhecimento roda no app de voz do celular, que tem a internet dele;
- o `<queries>` do `android.speech.RecognitionService`, sem o qual o Android 11+ esconde o reconhecimento do app.

O microfone é pedido só no primeiro toque em "Falar um lembrete". Antes do pedido do Android, uma frase diz para onde vai o áudio. A frase também pode ser escrita no mesmo lugar e passa pelo mesmo leitor.

## Consequências

- **Positivas:**
  - o `.apk` de release continua **sem `INTERNET`**, e o peso quase não muda: de 18,0 MB para 18,1 MB no arm64;
  - o texto aparece enquanto a pessoa fala;
  - sem reconhecimento ou sem permissão, escrever continua funcionando.
- **Negativas:**
  - **o áudio sai do app**: vai para o reconhecimento de voz do Android (na maioria dos celulares, o app do Google). Sem o português baixado para uso offline, esse serviço manda o áudio para os servidores do Google. Está no `docs/DADOS-PESSOAIS.md` e na frase antes do pedido;
  - não usamos `onDevice: true` (só no aparelho), porque ele falha nos celulares sem o português baixado. Fica como opção, se o autor preferir privacidade a funcionar em todo celular;
  - o tempo de pausa antes de parar de ouvir varia por aparelho: pedimos 3 s, e o Android pode ignorar;
  - mais um plugin de terceiros.
- **Na prática:**
  - o pacote fica só em `lib/plataforma/voz.dart`, atrás da interface `Voz`, que o teste troca por uma falsa;
  - o que só o celular confirma está no checklist do PR da #24: funcionar sem `INTERNET` no `.apk`, reconhecer offline e o tempo de pausa.
