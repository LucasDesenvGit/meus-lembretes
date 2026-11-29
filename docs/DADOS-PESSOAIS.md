# Dados pessoais

O que o app guarda, onde, e o que sai do celular. Tabela ou coluna com dado pessoal nova, permissão nova do Android ou lugar novo onde o dado é gravado atualiza este documento no mesmo PR.

## O que o app guarda

| Dado | Onde | Por quê |
|---|---|---|
| Título, nota, data, hora, quando foi criado e quando foi feito, de cada lembrete | o arquivo `meus_lembretes.db`, SQLite no armazenamento privado do app (`/data/data/<pacote>/databases/`), tabela `Lembrete` (#5) | é o próprio lembrete |
| Avisos agendados (título do lembrete e a hora) | o agendador de alarmes e as notificações do Android | para avisar na hora, com o app fechado |

Outros apps não leem o armazenamento privado. Quem tem o celular desbloqueado vê os lembretes, como em qualquer app.

## O que sai do celular

**Nada.** Sem servidor, sem conta, sem análise de uso e sem anúncio.
- A versão de release **não tem a permissão `INTERNET`** (só a de desenvolvimento, que o Flutter usa para o *hot reload*).
- O **backup automático do Android fica desligado** (`android:allowBackup="false"`): o banco não vai sozinho para o Google Drive ([ADR 0003](adr/0003-sqlite-no-aparelho-com-esquema-idempotente.md)).
- A cópia de segurança, quando chegar ([#12](https://github.com/LucasDesenvGit/meus-lembretes/issues/12)), só sai quando a pessoa pede, para onde ela escolher.

## Permissões do Android

| Permissão | Para quê | Desde |
|---|---|---|
| `POST_NOTIFICATIONS` | mostrar o aviso (Android 13 ou mais novo pergunta à pessoa) | #8 |
| `SCHEDULE_EXACT_ALARM` ou `USE_EXACT_ALARM` | avisar na hora exata, não "mais ou menos" | #8 |
| `RECEIVE_BOOT_COMPLETED` | reagendar os avisos depois que o celular reinicia | #8 |

## Apagar tudo

Desinstalar o app, ou Configurações do Android › Apps › Meus Lembretes › Armazenamento › Limpar dados.
