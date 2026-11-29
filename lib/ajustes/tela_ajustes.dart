import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';

/// Ajustes (#17, aprovada na #3). Por enquanto, o que o app faz com os dados e
/// as licenças; os avisos (#8) e a cópia de segurança (#12) entram aqui depois.
class TelaAjustes extends StatelessWidget {
  const TelaAjustes({super.key});

  @override
  Widget build(BuildContext context) {
    return Aba(
      titulo: 'Ajustes',
      filhos: [
        const _TituloDaSecao('Seus dados'),
        const Card(
          child: ListTile(
            leading: Icon(Icons.lock_outline_rounded),
            title: Text('Tudo fica neste celular'),
            subtitle: Text(
              'O app não usa a internet e não manda nada para fora. '
              'O backup automático do Android fica desligado.',
            ),
          ),
        ),
        const _TituloDaSecao('Sobre'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Licenças'),
            subtitle: const Text('Do Flutter e da fonte Plus Jakarta Sans'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Meus Lembretes',
            ),
          ),
        ),
      ],
    );
  }
}

/// Título de seção em versalete, como os grupos da tela Hoje no protótipo.
class _TituloDaSecao extends StatelessWidget {
  const _TituloDaSecao(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          texto.toUpperCase(),
          style: tema.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
