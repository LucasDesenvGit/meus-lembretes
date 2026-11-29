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

## Visual: a decidir no protótipo

A fonte, o formato dos cartões, a cor de cada grupo (atrasado, hoje), o ícone do app e o jeito de cada tela saem do protótipo da [#3](https://github.com/LucasDesenvGit/meus-lembretes/issues/3). O que for aprovado entra em "Padrões já adotados", com a data.

## Ao propor ou revisar

Separar explicitamente o que vem dessas fontes do que é **julgamento próprio** (escolha sem fonte direta) e dizer quando algo não foi conferido num celular de verdade. **Dúvida de visual se pergunta ao autor antes de implementar**, com opções numeradas e um exemplo. Fonte nova entra nesta tabela com link verificado, não citada de memória.
