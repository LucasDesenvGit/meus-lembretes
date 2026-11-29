# UI/UX: referências e padrões adotados

As fontes de UI/UX do projeto e os padrões que já saíram delas. Vale para quem propõe, revisa ou implementa tela, navegação, notificação, formulário ou texto. A base é o [`docs/UI-UX.md` do financas-local](https://github.com/LucasDesenvGit/financas-local/blob/develop/docs/UI-UX.md), com as referências de celular no lugar das de navegador.

## Referências obrigatórias

Ao propor, revisar ou implementar qualquer coisa de UI/UX, basear a recomendação nestas fontes e **citar qual princípio sustenta cada decisão**:

| Fonte | Usar para | Link |
|---|---|---|
| Shneiderman, *"Overview first, zoom and filter, then details-on-demand"* (IEEE VL, 1996) | Hoje e Agenda: o resumo primeiro, o detalhe ao tocar | [doi:10.1109/VL.1996.545307](https://doi.org/10.1109/VL.1996.545307) |
| Nielsen, 10 heurísticas de usabilidade (NN/g) | Avaliação geral; as mais usadas aqui: 1 *Visibility of System Status*, 2 *Match Between the System and the Real World* ("amanhã às 8h", não "29/11 08:00"), 3 *User Control and Freedom* (Desfazer), 4 *Consistency and Standards*, 5 *Error Prevention*, 8 *Aesthetic and Minimalist Design* | [nngroup.com/articles/ten-usability-heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) |
| Nielsen, *Progressive Disclosure* (NN/g) | O essencial primeiro; nota, repetição e concluídos atrás de um toque | [nngroup.com/articles/progressive-disclosure](https://www.nngroup.com/articles/progressive-disclosure/) |
| Harley, *Touch Targets on Touchscreens* (NN/g) | Tamanho e distância dos alvos de toque | [nngroup.com/articles/touch-target-size](https://www.nngroup.com/articles/touch-target-size/) |
| Google, *Touch target size* (Acessibilidade do Android) | Alvo de toque de **48×48 dp**, mais que o mínimo da WCAG | [support.google.com/accessibility/android/answer/7101858](https://support.google.com/accessibility/android/answer/7101858) |
| NN/g, *Basic Patterns for Mobile Navigation* | Barra de navegação embaixo, com poucos destinos e sempre visíveis | [nngroup.com/articles/mobile-navigation-patterns](https://www.nngroup.com/articles/mobile-navigation-patterns/) |
| Material Design 3, *Navigation bar* | A barra de baixo: 3 a 5 destinos, ícone e rótulo | [m3.material.io/components/navigation-bar/guidelines](https://m3.material.io/components/navigation-bar/guidelines) |
| Material Design 3, *Accessibility designing* | Estrutura da tela, ordem de leitura e foco | [m3.material.io/foundations/designing/structure](https://m3.material.io/foundations/designing/structure) |
| NN/g, *Confirmation Dialogs Can Prevent User Errors* | Confirmar só o que não dá para desfazer; o resto ganha Desfazer | [nngroup.com/articles/confirmation-dialog](https://www.nngroup.com/articles/confirmation-dialog/) |
| NN/g, *Designing Empty States in Complex Applications* | Tela vazia que ensina e oferece a próxima ação | [nngroup.com/articles/empty-state-interface-design](https://www.nngroup.com/articles/empty-state-interface-design/) |
| Android, *About notifications* | Canal, importância, ações na notificação | [developer.android.com/develop/ui/views/notifications](https://developer.android.com/develop/ui/views/notifications) |
| Android, *Notification runtime permission* e *Request runtime permissions* | Pedir permissão no contexto, com o motivo antes, e o app continuar útil se a pessoa negar | [notification-permission](https://developer.android.com/develop/ui/views/notifications/notification-permission), [requesting](https://developer.android.com/training/permissions/requesting) |
| Android, *Schedule alarms* | Alarme exato: quando usar e o que pede | [developer.android.com/develop/background-work/services/alarms/schedule](https://developer.android.com/develop/background-work/services/alarms/schedule) |
| Flutter, *Accessibility* | `Semantics`, escala de texto e os testes `meetsGuideline` | [docs.flutter.dev/ui/accessibility-and-internationalization/accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility) |
| WCAG 2.2, 1.4.3 *Contrast (Minimum)* (AA) | Texto ≥ 4,5:1 sobre o fundo (3:1 se grande); cores do tema conferidas em teste | [w3.org/WAI/WCAG22/Understanding/contrast-minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum) |
| WCAG 2.2, 1.4.11 *Non-text Contrast* (AA) | Círculo de concluir, borda de campo e foco ≥ 3:1 | [w3.org/WAI/WCAG22/Understanding/non-text-contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast) |
| WCAG 2.2, 1.4.4 *Resize Text* (AA) | A tela aguenta a fonte do sistema em 200% sem cortar texto | [w3.org/WAI/WCAG22/Understanding/resize-text](https://www.w3.org/WAI/WCAG22/Understanding/resize-text) |
| WCAG 2.2, 2.5.8 *Target Size (Minimum)* (AA) | O mínimo de 24×24; aqui vale o de 48 dp do Android | [w3.org/WAI/WCAG22/Understanding/target-size-minimum](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum) |
| WCAG 2.2, 2.5.1 *Pointer Gestures* (A) e 2.5.7 *Dragging Movements* (AA) | Deslizar nunca é o único caminho: há um botão que faz o mesmo | [pointer-gestures](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures), [dragging-movements](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements) |
| WCAG 2.2, 1.1.1 *Non-text Content* (A) | Botão só com ícone tem nome (`tooltip` ou `Semantics`) | [w3.org/WAI/WCAG22/Understanding/non-text-content](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content) |
| WCAG 2.2, 2.3.3 *Animation from Interactions* (AAA) | Animação curta, e nenhuma quando o sistema pede menos movimento | [w3.org/WAI/WCAG22/Understanding/animation-from-interactions](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions) |
| WCAG 2.2, 3.3.1 *Error Identification* (A) e 3.3.2 *Labels or Instructions* (A) | Campo com rótulo visível; erro diz o campo e o que falta, em texto | [error-identification](https://www.w3.org/WAI/WCAG22/Understanding/error-identification), [labels-or-instructions](https://www.w3.org/WAI/WCAG22/Understanding/labels-or-instructions) |

## Padrões já adotados

A partir das referências acima (seguir, salvo motivo registrado):
- **Alvo de toque de 48 dp** em todo botão, círculo de concluir e item de lista, conferido com `meetsGuideline(androidTapTargetGuideline)` no teste da tela (Google, *Touch target size*).
- **Botão só com ícone tem nome**: `tooltip` ou `Semantics(label:)`, conferido com `meetsGuideline(labeledTapTargetGuideline)` (WCAG 1.1.1).
- **Contraste conferido em teste**: as cores do tema no teste de contraste e `meetsGuideline(textContrastGuideline)` nas telas (WCAG 1.4.3 e 1.4.11).
- **Fonte do sistema respeitada**: toda tela testada também com `textScaler` 2,0, sem texto cortado nem rolagem para o lado (WCAG 1.4.4).
- **Gesto nunca sozinho**: deslizar para concluir ou trocar o mês tem botão equivalente (WCAG 2.5.1 e 2.5.7).
- **Desfazer antes de confirmar**: concluir e excluir mostram a barra de aviso com **Desfazer**; o modal de confirmação fica para o que não dá para desfazer. Quando houver modal, a pergunta diz o objeto ("Excluir o lembrete “Pagar a luz”?"), o botão diz o verbo e sai vermelho, e o foco começa no Cancelar, como na ADR 0057 do financas-local (Nielsen 3 e 5; NN/g, *Confirmation Dialogs*).
- **Data como se fala**: "hoje às 8:00", "amanhã", "sáb., 30 de nov.", em português, no formato de 24 horas (Nielsen 2).
- **Permissão no contexto**: a de notificação é pedida quando a pessoa salva o primeiro lembrete com hora, com uma frase antes dizendo para quê; se ela negar, o app continua funcionando e mostra o aviso de que não vai notificar, com o caminho para ligar (Android, *Request runtime permissions*).
- **Tela vazia ensina**: uma frase curta e o botão de criar, nunca só "Nada aqui" (NN/g, *Empty States*).
- **Escolher data sobe de nível pelo título**: no calendário, o título do mês leva aos meses do ano, e voltar sobe um nível antes de fechar, como na #264 do financas-local (Nielsen 4).
- **Animação curta**, de 150 a 250 ms, e nenhuma quando `MediaQuery.disableAnimations` está ligado (WCAG 2.3.3).
- **Tema claro e escuro** que segue o do sistema, com a paleta do financas-local (primária lilás `#6267DA` no claro, `#A3A6FF` no escuro) (Nielsen 4, entre os dois apps).

### Visual aprovado no protótipo (#3, 29/11/2026)

O autor aprovou o protótipo da [#3](https://github.com/LucasDesenvGit/meus-lembretes/issues/3) inteiro. O que não cita fonte acima é **julgamento próprio**, aprovado por ele:
- **Fonte:** Plus Jakarta Sans, de 400 a 800, empacotada no app ([ADR 0005](adr/0005-fonte-plus-jakarta-sans-empacotada-no-app.md)). Título da aba em 34 px e peso 800; título de seção em maiúsculas, 13 px e peso 700, na cor suave.
- **Barra de baixo:** Hoje, Agenda e Ajustes, com o indicador na primária suave (Material 3: de 3 a 5 destinos).
- **Novo lembrete:** botão flutuante com o texto "Novo lembrete", não só o "+" (Nielsen 6), que abre uma folha que sobe de baixo. Nela: "O que lembrar?", "Nota (opcional)", atalhos de data (Hoje, Amanhã, Outra data, Sem data) e de hora (09:00, 18:00, Outra), "Repetir", e a frase "O celular avisa hoje às 10:30." antes de salvar (Nielsen 1).
  - Como ficou no app (#6): a folha abre em Hoje e no dia todo; o atalho **Dia todo** entrou ao lado das horas, para dar para tirar a hora sem adivinhar (Nielsen 6, *julgamento próprio*); "Sem data" esconde a hora; "Repetir" chega com a #9, e a frase diz se e quando o celular avisa ("O celular avisa hoje às 10:30.", "a hora já passou, sem aviso"), para não prometer o que não vai acontecer (Nielsen 1, #8). Tocar no texto de um lembrete abre a mesma folha para editar, com o Excluir no topo. Com a tela Hoje vazia, o botão flutuante sai e fica o "Criar o primeiro lembrete" do meio, como no protótipo.
- **Hoje:** cartão de resumo no degradê da marca, com o anel de feitos sobre o total do dia; grupos Atrasados (cor negativa), Hoje (primária), Próximos 7 dias e Sem data (suave), cada um com a contagem, em blocos brancos de canto 16.
  - **Feitos hoje** (#38, aprovado pelo autor em 29/11/2026: grupo no fim, aberto). O que foi concluído hoje vai riscado para esse grupo, na cor positiva, do mais recente ao mais antigo, com "feito às 08:05". Tocar no visto verde desmarca, e a barra diz "Voltou para os pendentes: …" (Nielsen 1 e 3). Tocar de novo enquanto o título ainda risca desiste de concluir. A barra do concluir, com Desfazer, fecha sozinha, porque o feito continua à mostra. No outro dia, o grupo some, e os feitos ficam nos Concluídos. Opções que ele descartou: grupo fechado e feito riscado no lugar dele.
  - **Atrasado** é o de um dia que já passou. O de hoje com a hora passada fica em Hoje, com a hora em vermelho, para não pular de grupo ao longo do dia; e o de depois de 7 dias aparece só na Agenda (*julgamento próprio*, #7).
- **Concluir:** círculo de 22 px dentro de um alvo de 48; concluído vira o círculo cheio na cor positiva, com o visto, e o título riscado.
  - **O visto já aparece no círculo vazio** (#39, aprovado pelo autor em 29/11/2026), na cor da borda (vermelho no atrasado). No celular, o círculo vazio parecia o de escolher um item da lista (o *radio button* do Material 3), e não o de marcar como feito (Nielsen 2 e 4). Opções que ele descartou: deslizar a linha para concluir e um botão "Feito" escrito.
- **Agenda:** o mês num bloco, com até três pontos sob cada dia que tem lembrete (vermelho no atrasado) e o dia escolhido cheio na primária; embaixo, a lista do dia.
  - Como ficou no app (#10): ponto vermelho no lembrete pendente de um dia que passou, cinza no feito e lilás no que vem; hoje com borda e o escolhido cheio. O título sobe para os meses e os anos, e o voltar do Android desce para os dias antes de sair. O "+" da Agenda abre a folha já no dia escolhido (*julgamento próprio*). Na lista do dia, o feito continua lá, riscado, e volta com um toque.
- **Repetição (#9):** na folha, atalhos "Não repete / Todo dia / Toda semana / Todo mês / Todo ano" no lugar da linha "Repetir ›" do protótipo, do mesmo jeito dos atalhos de dia e hora (Nielsen 4, *julgamento próprio*); na toda semana, os dias de dom. a sáb., começando no da data. Na lista, o ícone de repetir com "todo dia", "seg. a sex.", "todo mês no dia 10". Concluir o que se repete leva para a próxima vez, e a barra de aviso diz quando ("Feito: Tomar o remédio · próximo amanhã", Nielsen 1); a vez feita fica nos Concluídos. A Agenda mostra só a próxima vez de cada um.
- **Avisos (#8):** a notificação tem o título do lembrete, "Hoje às 10:30" com a 1ª linha da nota, e os botões **Concluir** e **Adiar 10 min**, que funcionam com o app fechado. O lembrete do dia todo avisa às 09:00 (*julgamento próprio*). Ao salvar o primeiro lembrete que vai avisar, com as notificações desligadas, o quadro "Avisar na hora certa?" do protótipo explica para que servem antes do pedido do Android, uma vez por abertura; "Agora não" não impede nada, e Ajustes mostra se os avisos estão ligados, com o caminho para ligar (Android, *Request runtime permissions*).
- **Cópia de segurança (#12):** em Ajustes, "Exportar uma cópia" abre o seletor do Android para escolher onde guardar, e a barra de aviso lembra que a cópia tem todos os lembretes. "Importar uma cópia" mostra quantos lembretes vêm e quantos vão sair, e só troca depois do modal ("Trocar pelos lembretes da cópia?", com o Trocar em vermelho e o foco no Cancelar), porque não tem Desfazer (Nielsen 5; ADR 0057 do financas-local). Arquivo que não é cópia do app: a barra de aviso diz, e nada muda (WCAG 3.3.1).
- **Falar um lembrete (#24):** *julgamento próprio*, feito com o autor fora e **ainda não visto por ele**. A #24 pedia para perguntar antes; ficou para ele aprovar ou mudar.
  - **Onde fica:** na tela Hoje, o microfone num botão flutuante pequeno em cima do "Novo lembrete", e o "Falar um lembrete" embaixo do "Criar o primeiro lembrete" na tela vazia. Na Agenda, não.
  - **A folha:** sobe de baixo, como a de criar, com o círculo do microfone (cheio na primária enquanto ouve), a frase ouvida aparecendo entre aspas e o botão **Pronto**. O campo "Ou escreva aqui" fica sempre embaixo: escrever para de ouvir, e a frase passa pelo mesmo leitor.
  - **O que o app entendeu:** se a frase está clara, o lembrete já é criado, e a barra de aviso diz o que ficou ("Pagar a conta de luz · sex., 4 de dez. às 09:00"), com **Desfazer** (Nielsen 1 e 3; o padrão aprovado na #3).
  - **Na dúvida:** duas datas, uma hora que já passou ou uma repetição que o app não faz abrem a folha de criar já preenchida, com "Confira o que o app entendeu de “…”" e o motivo em cima (Nielsen 5 e 9). Sem entender o que lembrar, a frase inteira vira o título.
  - **O microfone:** antes do pedido do Android, a folha diz para onde vai o áudio, com o botão "Permitir o microfone" (Android, *Request runtime permissions*). Negado, sem internet ou sem reconhecimento no celular: a folha diz o motivo e o que fazer, e o campo de escrever continua lá. A situação é lida pelo leitor de tela a cada mudança (WCAG 4.1.3).
  - As horas de "de manhã", "à tarde" e "à noite" e o que fazer com "às 7" estão no comentário do spike [#20](https://github.com/LucasDesenvGit/meus-lembretes/issues/20).
- **Ícone do app:** o sino com o visto no degradê `#B9B6FF` → `#9FD2F6`, adaptável e com a versão monocromática.
- **Tela de abertura** na cor do fundo do tema, sem o clarão branco no escuro.

## Ao propor ou revisar

Separar explicitamente o que vem dessas fontes do que é **julgamento próprio** (escolha sem fonte direta) e dizer quando algo não foi conferido num celular de verdade. **Dúvida de visual se pergunta ao autor antes de implementar**, com opções numeradas e um exemplo. Fonte nova entra nesta tabela com link verificado, não citada de memória.
