# Meus Lembretes

Lembretes e tarefas no seu celular Android. Tudo fica **no aparelho**, num banco SQLite, e o aviso chega por notificação na hora certa, mesmo com o app fechado e sem internet.

> **Antes da primeira versão.** O andamento está no [épico #1](https://github.com/LucasDesenvGit/meus-lembretes/issues/1). Para testar já, instale a pré-versão "desenvolvimento" (abaixo).

## Instalar

1. No celular, abra os [Releases](https://github.com/LucasDesenvGit/meus-lembretes/releases) e baixe o `meus-lembretes-X.Y.Z.apk` da versão mais nova, em **Assets**. Antes da primeira versão, use a pré-versão **desenvolvimento**, que é trocada a cada mudança. O `-32bits` é só para celulares antigos, se o outro não instalar.
2. Abra o arquivo baixado. Na primeira vez, o Android pede para **permitir instalar apps desta fonte** (o navegador ou o app de arquivos): permita e volte.
3. Se o **Play Protect** avisar que o app é desconhecido, toque em **Mais detalhes › Instalar mesmo assim**. O app não está na Play Store, então o Google não o conhece.
4. **Para atualizar,** instale o `.apk` novo por cima: os lembretes continuam.

Para conferir que o `.apk` é o original:
- o SHA-256 do arquivo está no `SHA256SUMS.txt` do Release;
- o certificado da assinatura tem a impressão digital SHA-256 `AE:85:EE:8D:69:74:B6:21:FF:F5:69:F4:2B:63:57:F7:B9:66:89:E3:39:AC:CA:1E:EE:E9:4C:72:3D:5C:7F:BE`. Para ver, rode `apksigner verify --print-certs` no arquivo.

## O que tem

- **Hoje:** o que está atrasado, o de hoje e o que vem depois; concluir com um toque.
- **Lembrete** com título, nota, data e hora, ou sem data, como tarefa solta.
- **Aviso na hora**, com os botões **Concluir** e **Adiar** na própria notificação.
- **Repetição:** todo dia, em dias da semana, todo mês ou todo ano.
- **Agenda:** o mês num calendário, com os lembretes de cada dia.
- **Falar o lembrete:** "me lembra de pagar a luz sexta às nove" já vira o lembrete, com Desfazer. A frase também pode ser escrita.
- **Cópia de segurança:** exportar e importar todos os lembretes.
- Tema claro e escuro, que segue o do celular.

## Como funciona

```mermaid
flowchart LR
    voce(["Você"])
    subgraph cel["Seu celular Android"]
        app["Meus Lembretes<br/>app em Flutter"]
        db[("SQLite<br/>no armazenamento do app")]
        and["Android<br/>alarme e notificação"]
    end
    voce -->|"toques"| app
    app -->|"lê e grava"| db
    app -->|"agenda o aviso"| and
    and -->|"notificação na hora"| voce
```

Nada sai do celular pelo app: ele não tem servidor, não pede login e a versão de release não tem permissão de internet. A voz, se você usar, passa pelo reconhecimento de voz do Android. Detalhes em [Dados pessoais](docs/DADOS-PESSOAIS.md).

## Para quem desenvolve

[CONTRIBUINDO.md](CONTRIBUINDO.md) (fluxo, testes e CI), [docs/](docs/README.md) (arquitetura, banco, UI/UX e decisões) e [CLAUDE.md](CLAUDE.md) (regras para o Claude Code).

## Licença

[MIT](LICENSE).
