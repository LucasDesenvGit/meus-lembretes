import 'package:material_ui/material_ui.dart';

import '../plataforma/notificacoes/avisos.dart';
import '../plataforma/tema/paleta.dart';
import 'hoje.dart';
import 'lembrete.dart';
import 'plano_de_avisos.dart';
import 'repeticao.dart';
import 'repositorio_lembretes.dart';

/// O que a pessoa preencheu na folha.
typedef DadosDoLembrete = ({
  String titulo,
  String? nota,
  DateTime? data,
  HoraDoDia? hora,
  Repeticao? repeticao,
});

/// O que a folha devolve: salvar o que foi preenchido ou excluir.
sealed class RespostaDaFolha {
  const RespostaDaFolha();
}

class Salvar extends RespostaDaFolha {
  const Salvar(this.dados);
  final DadosDoLembrete dados;
}

class Excluir extends RespostaDaFolha {
  const Excluir();
}

/// Abre a folha (#6) e grava o que a pessoa escolheu: cria, salva ou exclui.
/// A barra de aviso diz o que aconteceu (Nielsen 1), e o excluir tem
/// Desfazer em vez de modal de confirmação (Nielsen 3; aprovado na #3).
/// Com os [avisos], salvar um lembrete que vai avisar oferece ligar as
/// notificações, se ainda estiverem desligadas (#8). Um lembrete novo começa
/// no [diaInicial] (o dia escolhido na Agenda, #10), ou hoje, ou já
/// preenchido com o [rascunho] (o que o app entendeu da frase falada, #24),
/// com o [aviso] do que conferir.
Future<void> criarOuEditar(
  BuildContext context, {
  required RepositorioLembretes lembretes,
  required DateTime Function() agora,
  Avisos? avisos,
  Lembrete? existente,
  DateTime? diaInicial,
  DadosDoLembrete? rascunho,
  String? aviso,
}) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final resposta = await showModalBottomSheet<RespostaDaFolha>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FolhaDoLembrete(
      existente: existente,
      agora: agora(),
      diaInicial: diaInicial,
      rascunho: rascunho,
      aviso: aviso,
    ),
  );

  void avisar(String texto, {Future<void> Function()? desfazer}) {
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          action: desfazer == null
              ? null
              : SnackBarAction(label: 'Desfazer', onPressed: desfazer),
        ),
      );
  }

  switch (resposta) {
    case null:
      return;
    case Salvar(:final dados) when existente == null:
      final novo = await lembretes.criar(
        titulo: dados.titulo,
        nota: dados.nota,
        data: dados.data,
        hora: dados.hora,
        repeticao: dados.repeticao,
      );
      avisar(
        'Criado para ${textoDoAgendamento(novo.data, novo.hora, agora())}',
      );
      if (avisos != null && context.mounted) {
        await oferecerAvisos(context, avisos, novo, agora());
      }
    case Salvar(:final dados):
      await lembretes.salvar(
        Lembrete(
          id: existente!.id,
          titulo: dados.titulo,
          nota: dados.nota,
          data: dados.data,
          hora: dados.hora,
          repeticao: dados.repeticao,
          concluidoEm: existente.concluidoEm,
          criadoEm: existente.criadoEm,
        ),
      );
      avisar('Salvo: ${dados.titulo.trim()}');
      final salvo = await lembretes.buscar(existente.id!);
      if (avisos != null && salvo != null && context.mounted) {
        await oferecerAvisos(context, avisos, salvo, agora());
      }
    case Excluir():
      await lembretes.excluir(existente!.id!);
      avisar(
        'Excluído: ${existente.titulo}',
        desfazer: () => lembretes.restaurar(existente),
      );
  }
}

/// O quadro do protótipo (#3), antes do pedido do Android: diz para que
/// servem as notificações, no momento em que fazem falta (Android, *Request
/// runtime permissions*). Só aparece se o [lembrete] vai mesmo avisar, se as
/// notificações estão desligadas e uma vez por abertura do app; negar não
/// impede nada, e o caminho para ligar fica em Ajustes.
Future<void> oferecerAvisos(
  BuildContext context,
  Avisos avisos,
  Lembrete lembrete,
  DateTime agora,
) async {
  final quando = quandoAvisar(lembrete);
  if (avisos.jaPerguntou || quando == null || !quando.isAfter(agora)) return;
  if (await avisos.ligados()) return;
  avisos.jaPerguntou = true;
  if (!context.mounted) return;
  final permitir = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: const Text('Avisar na hora certa?'),
      content: Text(
        'Para tocar “${lembrete.titulo}” '
        '${textoDoAgendamento(lembrete.data, lembrete.hora, agora)}, o Meus '
        'Lembretes precisa mostrar notificações.\n\nO app não usa a internet: '
        'nada sai do seu celular.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Agora não'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: const Text('Permitir'),
        ),
      ],
    ),
  );
  if (permitir ?? false) await avisos.pedirPermissao();
}

/// Os botões do pé da folha: 52 de altura e canto 16, como no protótipo. O
/// texto parte do estilo do tema, para não perder a fonte do app.
ButtonStyle _botaoGrande(ThemeData tema) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
  // Pouco espaço dos lados: "Cancelar" cabe numa linha em 1/3 da largura.
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  textStyle: WidgetStatePropertyAll(
    tema.textTheme.labelLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  ),
);

/// A folha que sobe de baixo para criar ou editar um lembrete (#6, aprovada
/// no protótipo da #3): título obrigatório, nota, quando e hora por atalhos,
/// com os seletores do Material para outra data ou hora, e a frase que diz
/// para quando ficou antes de salvar (Nielsen 1). Rótulo visível em todo
/// campo, e o erro diz o campo e o que falta (WCAG 3.3.1 e 3.3.2).
class FolhaDoLembrete extends StatefulWidget {
  const FolhaDoLembrete({
    super.key,
    this.existente,
    required this.agora,
    this.diaInicial,
    this.rascunho,
    this.aviso,
  });

  final Lembrete? existente;
  final DateTime agora;

  /// O dia de um lembrete novo; sem ele, hoje.
  final DateTime? diaInicial;

  /// Um lembrete novo já preenchido (o que o app entendeu da frase falada).
  final DadosDoLembrete? rascunho;

  /// O que conferir, em cima do título ("Tem mais de uma data.").
  final String? aviso;

  @override
  State<FolhaDoLembrete> createState() => _FolhaDoLembreteState();
}

class _FolhaDoLembreteState extends State<FolhaDoLembrete> {
  late final _titulo = TextEditingController(
    text: widget.existente?.titulo ?? widget.rascunho?.titulo,
  );
  late final _nota = TextEditingController(
    text: widget.existente?.nota ?? widget.rascunho?.nota,
  );
  final _focoDoTitulo = FocusNode();
  late DateTime? _data = switch ((widget.existente, widget.rascunho)) {
    (final existente?, _) => existente.data,
    (_, final rascunho?) => rascunho.data,
    _ => _dia(widget.diaInicial ?? widget.agora),
  };
  late HoraDoDia? _hora = widget.existente?.hora ?? widget.rascunho?.hora;
  late final Repeticao? _repeticaoInicial =
      widget.existente?.repeticao ?? widget.rascunho?.repeticao;
  late TipoDeRepeticao _repetir = tipoDe(_repeticaoInicial);

  /// Os dias da toda semana (1 é segunda, 7 é domingo); vazio, o dia da data.
  late Set<int> _diasDaSemana = switch (_repeticaoInicial) {
    TodaSemana(:final dias) => {...dias},
    _ => <int>{},
  };
  String? _erroDoTitulo;

  static DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _hoje => _dia(widget.agora);
  DateTime get _amanha => DateTime(_hoje.year, _hoje.month, _hoje.day + 1);

  @override
  void dispose() {
    _titulo.dispose();
    _nota.dispose();
    _focoDoTitulo.dispose();
    super.dispose();
  }

  Repeticao? get _repeticao => _data == null
      ? null
      : repeticaoPara(_repetir, _data!, diasDaSemana: _diasDaSemana);

  void _escolherData(DateTime? data) => setState(() {
    _data = data;
    if (data == null) {
      _hora = null;
      _repetir = TipoDeRepeticao.nao;
    }
  });

  Future<void> _outraData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data ?? _amanha,
      firstDate: DateTime(widget.agora.year - 1),
      lastDate: DateTime(widget.agora.year + 10, 12, 31),
      helpText: 'Escolha o dia',
    );
    if (escolhida != null) _escolherData(_dia(escolhida));
  }

  Future<void> _outraHora() async {
    final proxima = (widget.agora.hour + 1) % 24;
    final escolhida = await showTimePicker(
      context: context,
      initialTime: _hora == null
          ? TimeOfDay(hour: proxima, minute: 0)
          : TimeOfDay(hour: _hora!.horas, minute: _hora!.minutos),
      helpText: 'Escolha a hora',
    );
    if (escolhida != null) {
      setState(
        () => _hora = (horas: escolhida.hour, minutos: escolhida.minute),
      );
    }
  }

  void _salvar() {
    final titulo = _titulo.text.trim();
    if (titulo.isEmpty) {
      setState(() => _erroDoTitulo = 'Escreva o que lembrar.');
      _focoDoTitulo.requestFocus();
      return;
    }
    final nota = _nota.text.trim();
    Navigator.of(context).pop(
      Salvar((
        titulo: titulo,
        nota: nota.isEmpty ? null : nota,
        data: _data,
        hora: _data == null ? null : _hora,
        repeticao: _repeticao,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = context.paleta;
    final editando = widget.existente != null;
    final data = _data;
    final hora = _hora;
    final ehHoje = data != null && diasEntre(widget.agora, data) == 0;
    final ehAmanha = data != null && diasEntre(widget.agora, data) == 1;
    final outraData = data != null && !ehHoje && !ehAmanha;
    const atalhos = <HoraDoDia>[
      (horas: 9, minutos: 0),
      (horas: 18, minutos: 0),
    ];
    final outraHora = hora != null && !atalhos.contains(hora);
    final rotulo = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: tema.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      editando ? 'Editar lembrete' : 'Novo lembrete',
                      style: tema.textTheme.titleLarge,
                    ),
                  ),
                ),
                if (editando)
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(const Excluir()),
                    tooltip: 'Excluir',
                    color: p.negativo,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Fechar sem salvar',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (widget.aviso case final aviso?) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      aviso,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _titulo,
              focusNode: _focoDoTitulo,
              autofocus: !editando,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_erroDoTitulo != null) setState(() => _erroDoTitulo = null);
              },
              decoration: InputDecoration(
                labelText: 'O que lembrar?',
                errorText: _erroDoTitulo,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nota,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Detalhes, endereço, telefone…',
              ),
            ),
            const SizedBox(height: 18),
            Text('Quando', style: rotulo),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('Hoje'),
                  selected: ehHoje,
                  onSelected: (_) => _escolherData(_hoje),
                ),
                ChoiceChip(
                  label: const Text('Amanhã'),
                  selected: ehAmanha,
                  onSelected: (_) => _escolherData(_amanha),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.event_outlined, size: 18),
                  label: Text(
                    outraData ? rotuloDoDia(data, widget.agora) : 'Outra data',
                  ),
                  selected: outraData,
                  onSelected: (_) => _outraData(),
                ),
                ChoiceChip(
                  label: const Text('Sem data'),
                  selected: data == null,
                  onSelected: (_) => _escolherData(null),
                ),
              ],
            ),
            if (data != null) ...[
              const SizedBox(height: 14),
              Text('Hora', style: rotulo),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('Dia todo'),
                    selected: hora == null,
                    onSelected: (_) => setState(() => _hora = null),
                  ),
                  for (final atalho in atalhos)
                    ChoiceChip(
                      label: Text(horaParaTexto(atalho)),
                      selected: hora == atalho,
                      onSelected: (_) => setState(() => _hora = atalho),
                    ),
                  ChoiceChip(
                    avatar: const Icon(Icons.schedule_rounded, size: 18),
                    label: Text(outraHora ? horaParaTexto(hora) : 'Outra'),
                    selected: outraHora,
                    onSelected: (_) => _outraHora(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Repetir', style: rotulo),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (tipo, nome) in const [
                    (TipoDeRepeticao.nao, 'Não repete'),
                    (TipoDeRepeticao.dia, 'Todo dia'),
                    (TipoDeRepeticao.semana, 'Toda semana'),
                    (TipoDeRepeticao.mes, 'Todo mês'),
                    (TipoDeRepeticao.ano, 'Todo ano'),
                  ])
                    ChoiceChip(
                      label: Text(nome),
                      selected: _repetir == tipo,
                      onSelected: (_) => setState(() => _repetir = tipo),
                    ),
                ],
              ),
              if (_repetir == TipoDeRepeticao.semana) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    // A semana começa no domingo, como na Agenda.
                    for (final dia in const [7, 1, 2, 3, 4, 5, 6])
                      FilterChip(
                        label: Text(
                          semanaCurta[dia - 1],
                          semanticsLabel: nomesDaSemana[dia - 1],
                        ),
                        showCheckmark: false,
                        selected:
                            (_diasDaSemana.isEmpty
                                    ? {data.weekday}
                                    : _diasDaSemana)
                                .contains(dia),
                        onSelected: (marcado) => setState(() {
                          final dias = _diasDaSemana.isEmpty
                              ? {data.weekday}
                              : {..._diasDaSemana};
                          marcado ? dias.add(dia) : dias.remove(dia);
                          // Sempre pelo menos um dia.
                          if (dias.isNotEmpty) _diasDaSemana = dias;
                        }),
                      ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 18,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data == null
                        ? fraseDoAviso(null, null, widget.agora)
                        : [
                            fraseDoAviso(data, hora, widget.agora),
                            if (_repeticao case final r?)
                              'Repete ${textoDaRepeticao(r)}.',
                          ].join(' '),
                    style: TextStyle(
                      fontSize: 14,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: _botaoGrande(tema),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: _botaoGrande(tema),
                    onPressed: _salvar,
                    child: const Text('Salvar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
