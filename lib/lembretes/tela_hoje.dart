import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';

/// A tela inicial. #4: só a casca; a lista de atrasados, hoje e próximos chega
/// na #7 (Shneiderman: *overview first*).
class TelaHoje extends StatelessWidget {
  const TelaHoje({super.key});

  @override
  Widget build(BuildContext context) {
    return const Aba(
      titulo: 'Hoje',
      filhos: [
        AvisoVazio(
          icone: Icons.notifications_none_rounded,
          titulo: 'Nada para lembrar ainda',
          texto:
              'Anote o que precisa fazer e o celular avisa na hora certa, '
              'mesmo com o app fechado.',
        ),
      ],
    );
  }
}
