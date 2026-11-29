import 'package:material_ui/material_ui.dart';

/// O corpo de uma aba: o título grande e o conteúdo, numa rolagem só, para a
/// tela aguentar a fonte do sistema em 200% sem cortar nada (WCAG 2.2, 1.4.4).
class Aba extends StatelessWidget {
  const Aba({super.key, required this.titulo, required this.filhos});

  final String titulo;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Semantics(
          header: true,
          child: Text(titulo, style: Theme.of(context).textTheme.headlineLarge),
        ),
        ...filhos,
      ],
    );
  }
}

/// Tela vazia que ensina o que vai aparecer ali (NN/g, *Designing Empty
/// States in Complex Applications*).
class AvisoVazio extends StatelessWidget {
  const AvisoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
  });

  final IconData icone;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 96, 16, 0),
      child: Column(
        children: [
          Icon(icone, size: 56, color: tema.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            titulo,
            style: tema.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            texto,
            style: tema.textTheme.bodyLarge?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
