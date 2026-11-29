### Correções
- **Os lembretes não somem mais ao trocar de aba** (#37). Voltar para o Hoje, a Agenda ou os Ajustes mostra a tela como estava, na hora, com a mesma rolagem e o mesmo dia escolhido na Agenda.
  - Técnico: as abas ficam vivas num IndexedStack (lib/app.dart), em vez de refeitas a cada troca.
