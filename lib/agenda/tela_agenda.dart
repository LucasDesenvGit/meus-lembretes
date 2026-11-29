import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';

/// A agenda do mês. #4: só a casca; o calendário chega na #10.
class TelaAgenda extends StatelessWidget {
  const TelaAgenda({super.key});

  @override
  Widget build(BuildContext context) {
    return const Aba(
      titulo: 'Agenda',
      filhos: [
        AvisoVazio(
          icone: Icons.calendar_month_outlined,
          titulo: 'O mês num relance',
          texto: 'Os dias com lembrete vão aparecer marcados no calendário.',
        ),
      ],
    );
  }
}
