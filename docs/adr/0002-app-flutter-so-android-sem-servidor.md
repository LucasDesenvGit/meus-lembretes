# 0002. App em Flutter, só para Android, sem servidor

- **Status:** Aceita
- **Data:** 2026-11-28
- **Relacionadas:** [0003](0003-sqlite-no-aparelho-com-esquema-idempotente.md)

## Contexto

O autor pediu (28/11/2026) um agendador de tarefas e lembretes **no celular**, com banco SQLite, "leve e rápido" e com "um design bem legal", deixando a linguagem por nossa conta. O celular dele é **Android**. O app é de uma pessoa, os dados não precisam sair do aparelho e o aviso tem de chegar na hora, com o app fechado.

O autor já trabalha com Go, Angular (TypeScript), C# e Java. O código é escrito em boa parte com o Claude Code, que precisa rodar os testes sem um celular ligado.

## Alternativas consideradas

- **Kotlin com Jetpack Compose (nativo):** o `.apk` mais leve e acesso direto ao `AlarmManager`; mas os testes de tela pedem emulador ou Robolectric (CI mais lenta e pesada), Kotlin e Gradle seriam a parte maior do código, e o iPhone exigiria reescrever tudo.
- **React Native ou Expo (TypeScript):** reaproveita o TypeScript; mas roda um motor de JavaScript ao lado do app, traz mais dependências, e o alarme exato pede sair do Expo padrão.
- **Capacitor com Angular:** reaproveita o front-end e o CSS do financas-local; mas a tela é uma WebView, mais lenta para abrir e menos "de celular" ao toque, e as notificações dependem de um plugin.
- **PWA:** nada para instalar; mas no Android a notificação com o navegador fechado não é confiável, não há alarme exato e o armazenamento pode ser limpo pelo sistema.
- **Go com o gomobile:** a linguagem do back-end do financas-local; mas o Go não tem kit de telas para celular, e a tela teria de ser feita em Kotlin de qualquer jeito.
- **Flutter (Dart):** compilado para código nativo do ARM, telas desenhadas pelo próprio Flutter (controle total do visual), testes de tela que rodam no computador sem emulador (`flutter test`), e o mesmo código serve ao iPhone depois.

## Decisão

Usamos **Flutter (Dart)** para o app inteiro, **só para Android** por enquanto, **sem servidor**. O projeto Flutter fica na raiz do repositório. Pesou mais: o visual sob nosso controle e os testes de tela rápidos, no computador e na CI.

## Consequências

- **Positivas:** uma linguagem só; partida e rolagem de app nativo; testes de regra, banco e tela no `flutter test`, sem celular; o iPhone fica possível sem reescrever (com Mac ou build na nuvem).
- **Negativas:**
  - o `.apk` é maior que o de um app Kotlin puro (o motor do Flutter vai junto, uns 5 a 7 MB a mais); a meta de tamanho está no `docs/ARQUITETURA.md`;
  - Dart é linguagem nova para o autor;
  - avisos, alarmes e banco dependem de plugins mantidos por terceiros, e cada um pede ADR;
  - o Flutter lança versão a cada ~3 meses: a versão fica fixa no `pubspec.yaml` e na CI e sobe num PR próprio;
  - o que é do Android (permissões, alarme, reinício do aparelho) continua sendo configurado no `android/`, em XML e Kotlin.
- **Na prática:**
  - Flutter **3.50.1** (Dart 3.14) na máquina de quem desenvolve e na CI;
  - pacote `io.github.lucasdesenvgit.meus_lembretes`, `minSdk` 26 (Android 8.0) e só a pasta `android/`, sem `ios/`, `web/` ou desktop;
  - sem servidor: nada de HTTP no app, e a versão de release não tem a permissão `INTERNET`;
  - estado com o que o Flutter já traz (`ChangeNotifier`, `ValueNotifier`) e navegação pelo `Navigator`; pacote de estado ou de rotas pede ADR ([SIMPLICIDADE.md](../SIMPLICIDADE.md)).
