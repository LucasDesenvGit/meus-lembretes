# Meus Lembretes

Lembretes e tarefas no seu celular Android. Tudo fica **no aparelho**, num banco SQLite, e o aviso chega por notificação na hora certa, mesmo com o app fechado e sem internet.

> **Em construção.** O andamento está no [épico #1](https://github.com/LucasDesenvGit/meus-lembretes/issues/1); o `.apk` para instalar chega com a [#11](https://github.com/LucasDesenvGit/meus-lembretes/issues/11).

## O que vai ter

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
