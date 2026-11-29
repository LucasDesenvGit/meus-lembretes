import 'package:material_ui/material_ui.dart';

/// O corpo de uma aba: o título grande e o conteúdo, numa rolagem só, para a
/// tela aguentar a fonte do sistema em 200% sem cortar nada (WCAG 2.2, 1.4.4).
/// O [sobretitulo] vai em cima do título (o dia, na tela Hoje) e a [acao], à
/// direita dele; com a fonte grande, a ação desce para baixo do título.
class Aba extends StatelessWidget {
  const Aba({
    super.key,
    required this.titulo,
    this.sobretitulo,
    this.acao,
    required this.filhos,
  });

  final String titulo;
  final String? sobretitulo;
  final Widget? acao;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cabecalho = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sobretitulo != null)
          Text(
            sobretitulo!,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        Semantics(
          header: true,
          child: Text(titulo, style: tema.textTheme.headlineLarge),
        ),
      ],
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      children: [
        if (acao == null)
          cabecalho
        else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: [cabecalho, acao!],
          ),
        ...filhos,
      ],
    );
  }
}

/// Título de seção em maiúsculas, com a [contagem] ao lado quando houver; o
/// leitor de tela ouve "Atrasados, 1" (aprovado no protótipo da #3).
class TituloDeSecao extends StatelessWidget {
  const TituloDeSecao(
    this.texto, {
    super.key,
    this.cor,
    this.contagem,
    this.fundoDaContagem,
  });

  final String texto;
  final Color? cor;
  final int? contagem;
  final Color? fundoDaContagem;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final corUsada = cor ?? esquema.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Semantics(
        header: true,
        label: contagem == null ? texto : '$texto, $contagem',
        container: true,
        excludeSemantics: true,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              texto.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: corUsada,
              ),
            ),
            if (contagem != null)
              Container(
                constraints: const BoxConstraints(minWidth: 22),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: fundoDaContagem ?? esquema.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  '$contagem',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: corUsada,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tela vazia que ensina o que vai aparecer ali e oferece a próxima [acao]
/// (NN/g, *Designing Empty States in Complex Applications*).
class AvisoVazio extends StatelessWidget {
  const AvisoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.acao,
  });

  final IconData icone;
  final String titulo;
  final String texto;
  final Widget? acao;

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
          if (acao != null) ...[const SizedBox(height: 20), acao!],
        ],
      ),
    );
  }
}
