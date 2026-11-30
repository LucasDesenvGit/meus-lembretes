import 'package:material_ui/material_ui.dart';

import '../plataforma/tema/paleta.dart';

/// Um bloco branco de canto 16 com as [linhas] separadas por uma divisória
/// (aprovado no protótipo da #3). Usado na tela Hoje e nos Concluídos.
class BlocoDeLinhas extends StatelessWidget {
  const BlocoDeLinhas({super.key, required this.linhas});

  final List<Widget> linhas;

  @override
  Widget build(BuildContext context) {
    final linha = context.paleta.linha;
    return Card(
      child: Column(
        children: [
          for (final (i, item) in linhas.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: linha),
            item,
          ],
        ],
      ),
    );
  }
}

/// Um lembrete numa lista (#7): o círculo de concluir, com alvo de toque de
/// 48 dp e o nome dito ao leitor de tela (WCAG 2.5.8 e 1.1.1), o título e,
/// embaixo, quando é e o começo da nota. O círculo já mostra o visto, na cor
/// da borda, para não parecer o de escolher um item da lista (#39; Nielsen 2
/// e 4; aprovado pelo autor). Só mostra: quem decide o que o toque
/// faz é a tela, por [onAlternar] (o círculo) e [onAbrir] (o texto, que abre
/// a edição, #6).
class LinhaDeLembrete extends StatelessWidget {
  const LinhaDeLembrete({
    super.key,
    required this.titulo,
    this.quando,
    this.iconeQuando = Icons.schedule_rounded,
    this.nota,
    this.repeticao,
    this.atrasado = false,
    this.feito = false,
    required this.onAlternar,
    this.onAbrir,
  });

  final String titulo;
  final String? quando;
  final IconData iconeQuando;
  final String? nota;

  /// Como se repete, já em texto ("todo dia"), ou `null`.
  final String? repeticao;

  /// Pinta o círculo, o visto e o "quando" na cor de alerta.
  final bool atrasado;

  /// Círculo cheio na cor positiva, com o visto claro, e o título riscado.
  final bool feito;
  final VoidCallback onAlternar;
  final VoidCallback? onAbrir;

  /// O texto vira um alvo de toque de 48 dp que abre a edição; o leitor de
  /// tela diz "editar" ao tocar (WCAG 2.5.8 e 4.1.2).
  Widget _abrivel(Widget texto) {
    if (onAbrir == null) return texto;
    return Semantics(
      onTapHint: 'editar',
      child: InkWell(
        onTap: onAbrir,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: texto,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final semAnimacao = MediaQuery.disableAnimationsOf(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 5, 14, 5),
        child: Row(
          children: [
            IconButton(
              onPressed: onAlternar,
              tooltip: feito ? 'Reabrir “$titulo”' : 'Concluir “$titulo”',
              icon: AnimatedContainer(
                duration: semAnimacao
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: feito ? p.positivo : Colors.transparent,
                  border: feito
                      ? null
                      : Border.all(
                          width: 2,
                          color: atrasado ? p.negativo : p.borda,
                        ),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: feito
                      ? p.positivoTexto
                      : atrasado
                      ? p.negativo
                      : p.borda,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _abrivel(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: feito ? p.textoSuave : p.textoForte,
                        decoration: feito ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (quando != null ||
                        nota != null ||
                        repeticao != null) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        children: [
                          if (quando != null)
                            _Detalhe(
                              icone: iconeQuando,
                              texto: quando!,
                              cor: atrasado && !feito
                                  ? p.negativo
                                  : p.textoSuave,
                              forte: atrasado && !feito,
                            ),
                          if (repeticao != null)
                            _Detalhe(
                              icone: Icons.repeat_rounded,
                              texto: repeticao!,
                              cor: p.textoSuave,
                            ),
                          if (nota != null)
                            _Detalhe(
                              icone: Icons.notes_rounded,
                              texto: nota!,
                              cor: p.textoSuave,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detalhe extends StatelessWidget {
  const _Detalhe({
    required this.icone,
    required this.texto,
    required this.cor,
    this.forte = false,
  });

  final IconData icone;
  final String texto;
  final Color cor;
  final bool forte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: cor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: cor,
              fontWeight: forte ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
