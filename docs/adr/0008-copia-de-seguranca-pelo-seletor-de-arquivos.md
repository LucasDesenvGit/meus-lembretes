# 0008. Cópia de segurança: o arquivo do banco, pelo seletor de arquivos do Android

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md), [0003](0003-sqlite-no-aparelho-com-esquema-idempotente.md)

## Contexto

Com o backup automático do Android desligado (ADR 0003), trocar de celular ou formatar perde os lembretes. A #12 pede exportar e importar, com a cópia indo só para onde a pessoa escolher, sem o app mandar nada sozinho e sem internet (ADR 0002).

## Alternativas consideradas

- **Compartilhar (`share_plus`) para exportar e outro plugin para importar:** o menu de compartilhar é familiar; mas são dois plugins, e "compartilhar" para o Drive cria um arquivo sem a pessoa escolher a pasta.
- **Gravar em Downloads pelo MediaStore:** sem escolher nada; mas pede código Kotlin ou outro plugin, e a importação continua precisando de um seletor.
- **Exportar em JSON:** legível e independente do esquema; mas é um segundo formato para manter e validar, e o banco já chega ao esquema atual sozinho (ADR 0003).
- **`file_picker`, com o arquivo do banco:** um plugin só, que usa o seletor do próprio Android (SAF) para guardar e para escolher, sem permissão de armazenamento.

## Decisão

Usamos o **`file_picker`** para guardar e escolher a cópia, que é o **próprio arquivo do banco** (`meus-lembretes-AAAA-MM-DD.db`). Importar confere que é uma cópia do app, aplica o esquema (uma cópia antiga ganha as colunas novas), mostra quantos lembretes vêm e troca tudo numa transação, depois de confirmar no modal.

## Consequências

- **Positivas:** a pessoa decide onde a cópia fica (Drive, Downloads, e-mail); nenhuma permissão nova; qualquer cópia antiga entra no app novo.
- **Negativas:**
  - a cópia **não é criptografada**: quem tiver o arquivo lê os lembretes (está no `docs/DADOS-PESSOAIS.md` e na barra de aviso ao exportar);
  - importar troca tudo e não tem Desfazer: por isso o modal, com o número de lembretes;
  - mais um plugin de terceiros, com o seu peso no `.apk` (medido no PR da #12);
  - o arquivo é lido inteiro na memória: serve para os poucos KB de um app de lembretes, não para anexos.
- **Na prática:**
  - a regra fica em `lib/lembretes/copia_de_seguranca.dart`; o plugin, só em `lib/plataforma/arquivos.dart`, como funções que o teste troca;
  - depois de importar, o repositório avisa, e os avisos se refazem sozinhos (ADR 0007).
