import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';
import 'hoje.dart';
import 'lembrete.dart';
import 'lista.dart';
import 'repositorio_lembretes.dart';

/// Os concluídos (#7), a um toque da tela Hoje (*progressive disclosure*), do
/// mais recente ao mais antigo. Tocar no círculo devolve aos pendentes, com
/// Desfazer na barra de aviso (Nielsen 3).
class TelaConcluidos extends StatefulWidget {
  const TelaConcluidos({
    super.key,
    required this.lembretes,
    required this.agora,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;

  @override
  State<TelaConcluidos> createState() => _TelaConcluidosState();
}

class _TelaConcluidosState extends State<TelaConcluidos> {
  List<Lembrete>? _concluidos;

  @override
  void initState() {
    super.initState();
    widget.lembretes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    widget.lembretes.removeListener(_carregar);
    super.dispose();
  }

  Future<void> _carregar() async {
    final concluidos = await widget.lembretes.concluidos();
    if (mounted) setState(() => _concluidos = concluidos);
  }

  Future<void> _reabrir(Lembrete lembrete) async {
    final id = lembrete.id!;
    final mensageiro = ScaffoldMessenger.of(context);
    // A vez feita de um que se repete volta para ele: o Desfazer conclui o
    // que ficou pendente, não a cópia, que saiu (#38).
    final pendente = await widget.lembretes.reabrir(id);
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Voltou para os pendentes: ${lembrete.titulo}'),
          persist: false,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => widget.lembretes.concluir(pendente),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final agora = widget.agora();
    final concluidos = _concluidos;
    return Scaffold(
      appBar: AppBar(title: const Text('Concluídos')),
      body: switch (concluidos) {
        null => const SizedBox.shrink(),
        [] => ListView(
          children: const [
            AvisoVazio(
              icone: Icons.task_alt_rounded,
              titulo: 'Nada concluído ainda',
              texto: 'O que você concluir na tela Hoje aparece aqui.',
            ),
          ],
        ),
        _ => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            BlocoDeLinhas(
              linhas: [
                for (final lembrete in concluidos)
                  LinhaDeLembrete(
                    key: ValueKey(lembrete.id),
                    titulo: lembrete.titulo,
                    quando: textoFeito(lembrete.concluidoEm!, agora),
                    iconeQuando: Icons.task_alt_rounded,
                    feito: true,
                    onAlternar: () => _reabrir(lembrete),
                  ),
              ],
            ),
          ],
        ),
      },
    );
  }
}
