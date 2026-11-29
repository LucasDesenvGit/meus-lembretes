# Dados pessoais

O que o app guarda, onde, e o que sai do celular. Tabela ou coluna com dado pessoal nova, permissão nova do Android ou lugar novo onde o dado é gravado atualiza este documento no mesmo PR.

## O que o app guarda

| Dado | Onde | Por quê |
|---|---|---|
| Título, nota, data, hora, quando foi criado, quando foi feito, para quando foi adiado e como se repete, de cada lembrete | o arquivo `meus_lembretes.db`, SQLite no armazenamento privado do app (`/data/data/<pacote>/databases/`), tabela `Lembrete` (#5) | é o próprio lembrete |
| Avisos agendados (título, a 1ª linha da nota e a hora) | o agendador de alarmes do Android e as preferências privadas do app, onde o `flutter_local_notifications` os guarda para reagendar depois de reiniciar ([ADR 0007](adr/0007-avisos-por-notificacao-local-com-alarme-exato.md)) | para avisar na hora, com o app fechado |
| Se o app já ofereceu ligar as notificações | só na memória, até fechar o app | para não perguntar a cada lembrete salvo |

Outros apps não leem o armazenamento privado. Quem tem o celular desbloqueado vê os lembretes, como em qualquer app.

## O que sai do celular

**Nada.** Sem servidor, sem conta, sem análise de uso e sem anúncio.
- A versão de release **não tem a permissão `INTERNET`** (só a de desenvolvimento, que o Flutter usa para o *hot reload*).
- O **backup automático do Android fica desligado** (`android:allowBackup="false"`): o banco não vai sozinho para o Google Drive ([ADR 0003](adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)).
- A **cópia de segurança** (Ajustes, [ADR 0008](adr/0008-copia-de-seguranca-pelo-seletor-de-arquivos.md)) só sai quando a pessoa pede, para onde ela escolher no seletor do Android. É o arquivo do banco inteiro, **sem criptografia**: quem tiver o arquivo lê todos os lembretes. Para importar, o app copia o arquivo para `importacao.db`, na pasta privada dele, lê e apaga.

## Permissões do Android

| Permissão | Para quê | Desde |
|---|---|---|
| `POST_NOTIFICATIONS` | mostrar o aviso; no Android 13 ou mais novo, o app explica para que serve e só então o Android pergunta à pessoa | #8 |
| `USE_EXACT_ALARM` (e `SCHEDULE_EXACT_ALARM` só até o Android 12) | avisar na hora exata, não "mais ou menos"; não pergunta nada à pessoa | #8 |
| `RECEIVE_BOOT_COMPLETED` | reagendar os avisos depois que o celular reinicia ou o app é atualizado | #8 |
| `VIBRATE` | vibrar com o aviso (vem do plugin) | #8 |

## Apagar tudo

Desinstalar o app, ou Configurações do Android › Apps › Meus Lembretes › Armazenamento › Limpar dados.
