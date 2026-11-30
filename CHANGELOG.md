# Changelog

O que mudou em cada versão publicada do Meus Lembretes. É montado na publicação a partir dos arquivos de [`changelog.d/`](changelog.d/LEIA-ME.md): não edite à mão.

## [0.1.0] — 2026-11-29

### Funcionalidades
- **Agenda do mês** (#10). O mês num calendário, com marca nos dias que têm lembrete (vermelha no atrasado) e a lista do dia escolhido embaixo, onde dá para concluir e editar. As setas ou o deslizar trocam o mês, o título leva aos meses e aos anos, e o "+" cria no dia escolhido.
- **Os lembretes têm onde ficar guardados** (#5). O app ganha o banco dentro do próprio celular, onde os lembretes vão ficar quando as telas de criar e listar chegarem. Nada sai do aparelho.
  - Técnico: tabela Lembrete em banco/01-estrutura.sql, aplicada a cada abertura (ADR 0003), e o RepositorioLembretes com consultas parametrizadas.
- **Cópia de segurança** (#12). Em Ajustes, exporte um arquivo com todos os lembretes para onde quiser (Drive, Downloads, e-mail) e importe de volta num celular novo. Antes de trocar, o app mostra quantos lembretes vêm. A cópia não é criptografada: guarde num lugar só seu.
  - Técnico: file_picker, sem permissão de armazenamento (ADR 0008).
- **Criar, editar e excluir lembretes** (#6). O botão Novo lembrete abre uma folha com o que lembrar, a nota, o dia e a hora, por atalhos ou pelos seletores de data e hora. Tocar num lembrete abre a mesma folha para editar; excluir não pergunta e oferece Desfazer.
- **O app abre no celular** (#4). Duas abas na barra de baixo, Hoje e Agenda, ainda vazias, com o tema claro ou escuro que segue o do celular e as cores do Finanças Local.
  - Técnico: Flutter 3.50.1, pacote io.github.lucasdesenvgit.meus_lembretes, minSdk 26, sem a permissão INTERNET na release e com allowBackup desligado (ADRs 0002 e 0003).
- **O app aprende a ler uma frase** (#21, #22, #23). "Me lembra de pagar a luz sexta às nove" vira o lembrete "Pagar a luz", na sexta, às 9:00; "academia toda segunda e quarta às 7" já sai repetindo. Tudo no celular, sem internet. A tela de falar chega com a #24.
  - Técnico: lib/lembretes/leitor_de_frase.dart (lerQuando, lerRepeticao, lerFrase), Dart puro com tabelas const e o corpus em test/lembretes/leitor_de_frase_test.dart.
- **Falar um lembrete** (#24). Na tela Hoje, toque no microfone e diga "me lembra de pagar a luz sexta às nove": o lembrete já fica criado, e a barra de aviso mostra o que o app entendeu, com Desfazer. Na dúvida, a folha abre preenchida para conferir. Também dá para escrever a frase.
  - Técnico: speech_to_text, só a permissão RECORD_AUDIO, sem INTERNET (ADR 0009).
- **O celular avisa na hora do lembrete** (#8). A notificação chega na hora marcada, mesmo com o app fechado e depois de reiniciar o celular, com os botões Concluir e Adiar 10 min. O lembrete do dia todo avisa às 9h. Ao salvar o primeiro lembrete com aviso, o app explica para que servem as notificações antes de pedir; em Ajustes dá para ver se estão ligadas.
  - Técnico: flutter_local_notifications com alarme exato (USE_EXACT_ALARM), coluna Lembrete.AdiadoPara e compileSdk 37 (ADR 0007).
- **Lembretes que se repetem** (#9). Todo dia, em dias da semana escolhidos, todo mês ou todo ano. Concluir leva o lembrete para a próxima vez e diz quando é, e o aviso toca em cada vez, mesmo sem concluir a anterior. O "todo dia 31" cai no fim dos meses curtos.
  - Técnico: coluna Lembrete.Repeticao; o concluir devolve o próprio Desfazer.
- **Tela Hoje com os seus lembretes** (#7). Mostra o resumo do dia e os grupos Atrasados, Hoje, Próximos 7 dias e Sem data. Um toque no círculo conclui o lembrete, com Desfazer na barra de aviso; os feitos ficam no botão Concluídos, de onde voltam com outro toque.
- **Visual novo: fonte, aba Ajustes e ícone** (#17). O app ganha a fonte Plus Jakarta Sans, a aba Ajustes (o que acontece com seus dados e as licenças) e o ícone do sino com o visto. A abertura já sai na cor do tema, sem o clarão branco no escuro.
  - Técnico: fonte empacotada com a licença OFL (ADR 0005); ícone adaptável em vetor, sem PNG.

### Correções
- **Os lembretes não somem mais ao trocar de aba** (#37). Voltar para o Hoje, a Agenda ou os Ajustes mostra a tela como estava, na hora, com a mesma rolagem e o mesmo dia escolhido na Agenda.
  - Técnico: as abas ficam vivas num IndexedStack (lib/app.dart), em vez de refeitas a cada troca.
- **Desmarcar o que foi concluído** (#38). O que você conclui hoje fica riscado no grupo **Feitos hoje**, no fim da tela Hoje, e tocar de novo no visto desmarca. Tocar de novo logo depois de concluir desiste. No lembrete que se repete, desmarcar o traz de volta para aquele dia, sem sobrar um repetido. A barra com Desfazer agora fecha sozinha.
  - Técnico: coluna Lembrete.Origem (a vez feita aponta para o original); reabrir devolve o id do que ficou pendente.
- **O círculo de concluir mostra o visto** (#39). Antes vazio, ele parecia o de escolher um item da lista; agora o visto aparece apagado dentro dele e fica verde ao concluir.

### Publicação e documentação
- **Instalar pelo Release** (#11). O app sai assinado, pronto para instalar no celular a partir da página de Releases do GitHub, e cada versão nova instala por cima da anterior sem perder os lembretes. O README tem o passo a passo e como conferir que o arquivo é o original.
  - Técnico: workflow Versão (.github/workflows/versao.yml), scripts/publicar.sh e a chave nos segredos do GitHub (ADR 0010).
