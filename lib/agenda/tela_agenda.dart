import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';
import '../lembretes/folha_lembrete.dart';
import '../lembretes/hoje.dart';
import '../lembretes/lembrete.dart';
import '../lembretes/lista.dart';
import '../lembretes/repeticao.dart';
import '../lembretes/repositorio_lembretes.dart';
import '../plataforma/notificacoes/avisos.dart';
import '../plataforma/tema/paleta.dart';
import 'calendario.dart';

/// A Agenda (#10, aprovada no protótipo da #3): o mês num quadro, com marcas
/// nos dias que têm lembrete, e a lista do dia escolhido embaixo
/// (Shneiderman: *overview first, then details-on-demand*). O título sobe de
/// nível (meses, anos), como no financas-local; as setas e o deslizar trocam
/// o mês, e o gesto nunca é o único caminho (WCAG 2.5.1). As regras estão em
/// `calendario.dart`; a tela se refaz quando o repositório avisa.
class TelaAgenda extends StatefulWidget {
  const TelaAgenda({
    super.key,
    required this.lembretes,
    required this.agora,
    this.avisos,
    this.aoEscolherDia,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;
  final Avisos? avisos;

  /// Avisa o dia escolhido, para o botão de criar começar nele.
  final ValueChanged<DateTime>? aoEscolherDia;

  @override
  State<TelaAgenda> createState() => _TelaAgendaState();
}

class _TelaAgendaState extends State<TelaAgenda> {
  late DateTime _escolhido;
  late DateTime _mes;
  NivelDoCalendario _nivel = NivelDoCalendario.dias;
  Map<DateTime, List<Lembrete>> _porDia = const {};

  DateTime get _hoje {
    final agora = widget.agora();
    return DateTime(agora.year, agora.month, agora.day);
  }

  @override
  void initState() {
    super.initState();
    _escolhido = _hoje;
    _mes = inicioDoMes(_escolhido);
    widget.lembretes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    widget.lembretes.removeListener(_carregar);
    super.dispose();
  }

  Future<void> _carregar() async {
    final grade = diasDaGrade(_mes);
    final doPeriodo = await widget.lembretes.doPeriodo(grade.first, grade.last);
    if (mounted) setState(() => _porDia = porDia(doPeriodo));
  }

  void _irPara(DateTime mes, {DateTime? escolher}) {
    setState(() {
      _mes = inicioDoMes(mes);
      _nivel = NivelDoCalendario.dias;
      if (escolher != null) _escolhido = escolher;
    });
    if (escolher != null) widget.aoEscolherDia?.call(escolher);
    _carregar();
  }

  void _escolher(DateTime dia) {
    setState(() => _escolhido = dia);
    widget.aoEscolherDia?.call(dia);
    if (dia.month != _mes.month || dia.year != _mes.year) _irPara(dia);
  }

  /// As setas e o deslizar: um mês, um ano ou uma página de 12 anos.
  void _andar(int passo) => setState(() {
    _mes = switch (_nivel) {
      NivelDoCalendario.dias => DateTime(_mes.year, _mes.month + passo),
      NivelDoCalendario.meses => DateTime(_mes.year + passo, _mes.month),
      NivelDoCalendario.anos => DateTime(_mes.year + 12 * passo, _mes.month),
    };
    if (_nivel == NivelDoCalendario.dias) _carregar();
  });

  void _subir() => setState(() {
    _nivel = _nivel == NivelDoCalendario.dias
        ? NivelDoCalendario.meses
        : NivelDoCalendario.anos;
  });

  Future<void> _alternar(Lembrete lembrete) async {
    final id = lembrete.id!;
    final mensageiro = ScaffoldMessenger.of(context);
    final concluir = !lembrete.concluido;
    final texto = concluir
        ? textoAoConcluir(lembrete, widget.agora())
        : 'Voltou para os pendentes: ${lembrete.titulo}';
    final Future<void> Function() desfazer;
    if (concluir) {
      desfazer = await widget.lembretes.concluir(id);
    } else {
      // A vez feita de um que se repete volta para ele: o Desfazer conclui
      // o que ficou pendente, não a cópia, que saiu (#38).
      final pendente = await widget.lembretes.reabrir(id);
      desfazer = () => widget.lembretes.concluir(pendente);
    }
    // A barra fecha sozinha: o feito continua na lista, e o toque no
    // círculo também desfaz (#38).
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          persist: false,
          action: SnackBarAction(label: 'Desfazer', onPressed: desfazer),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final agora = widget.agora();
    final doDia = _porDia[_escolhido] ?? const <Lembrete>[];
    final tema = Theme.of(context);

    return PopScope(
      // Voltar desce para os dias antes de sair da Agenda.
      canPop: _nivel == NivelDoCalendario.dias,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) setState(() => _nivel = NivelDoCalendario.dias);
      },
      child: Aba(
        titulo: 'Agenda',
        acao: FilledButton.tonal(
          onPressed: () => _irPara(_hoje, escolher: _hoje),
          child: const Text('Hoje'),
        ),
        filhos: [
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
              child: Column(
                children: [
                  _Cabecalho(
                    titulo: switch (_nivel) {
                      NivelDoCalendario.dias => textoDoMes(_mes),
                      NivelDoCalendario.meses => '${_mes.year}',
                      NivelDoCalendario.anos =>
                        '${inicioDaPaginaDeAnos(_mes.year)}–'
                            '${inicioDaPaginaDeAnos(_mes.year) + 11}',
                    },
                    podeSubir: _nivel != NivelDoCalendario.anos,
                    nivel: _nivel,
                    aoSubir: _subir,
                    aoAndar: _andar,
                  ),
                  GestureDetector(
                    onHorizontalDragEnd: (fim) {
                      final velocidade = fim.primaryVelocity ?? 0;
                      if (velocidade.abs() > 200) {
                        _andar(velocidade < 0 ? 1 : -1);
                      }
                    },
                    child: switch (_nivel) {
                      NivelDoCalendario.dias => _GradeDosDias(
                        mes: _mes,
                        escolhido: _escolhido,
                        agora: agora,
                        porDia: _porDia,
                        aoEscolher: _escolher,
                      ),
                      NivelDoCalendario.meses => _GradeDeEscolha(
                        rotulos: [
                          for (var m = 1; m <= 12; m++) mesesCurtos[m - 1],
                        ],
                        nomes: [
                          for (var m = 1; m <= 12; m++)
                            '${nomesDosMeses[m - 1]} de ${_mes.year}',
                        ],
                        escolhido: _mes.month - 1,
                        atual: _mes.year == agora.year ? agora.month - 1 : null,
                        aoEscolher: (i) => _irPara(DateTime(_mes.year, i + 1)),
                      ),
                      NivelDoCalendario.anos => _GradeDeEscolha(
                        rotulos: [
                          for (var i = 0; i < 12; i++)
                            '${inicioDaPaginaDeAnos(_mes.year) + i}',
                        ],
                        nomes: [
                          for (var i = 0; i < 12; i++)
                            '${inicioDaPaginaDeAnos(_mes.year) + i}',
                        ],
                        escolhido: _mes.year - inicioDaPaginaDeAnos(_mes.year),
                        atual: agora.year - inicioDaPaginaDeAnos(_mes.year),
                        aoEscolher: (i) => setState(() {
                          _mes = DateTime(
                            inicioDaPaginaDeAnos(_mes.year) + i,
                            _mes.month,
                          );
                          _nivel = NivelDoCalendario.meses;
                        }),
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
            child: Semantics(
              header: true,
              container: true,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    textoDoDia(_escolhido),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: tema.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    resumoDoDiaNaAgenda(doDia),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (doDia.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(
                'Toque em + para criar um lembrete para este dia.',
                style: TextStyle(
                  fontSize: 14,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            BlocoDeLinhas(
              linhas: [
                for (final lembrete in doDia)
                  LinhaDeLembrete(
                    key: ValueKey(lembrete.id),
                    titulo: lembrete.titulo,
                    quando: lembrete.hora == null
                        ? 'dia todo'
                        : horaParaTexto(lembrete.hora!),
                    iconeQuando: lembrete.hora == null
                        ? Icons.event_outlined
                        : Icons.schedule_rounded,
                    nota: lembrete.nota?.split('\n').first,
                    repeticao: lembrete.repeticao == null
                        ? null
                        : textoDaRepeticao(lembrete.repeticao!),
                    atrasado: estaAtrasado(lembrete, agora),
                    feito: lembrete.concluido,
                    onAlternar: () => _alternar(lembrete),
                    onAbrir: () => criarOuEditar(
                      context,
                      lembretes: widget.lembretes,
                      agora: widget.agora,
                      avisos: widget.avisos,
                      existente: lembrete,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// O título do quadro (botão que sobe de nível) e as setas.
class _Cabecalho extends StatelessWidget {
  const _Cabecalho({
    required this.titulo,
    required this.podeSubir,
    required this.nivel,
    required this.aoSubir,
    required this.aoAndar,
  });

  final String titulo;
  final bool podeSubir;
  final NivelDoCalendario nivel;
  final VoidCallback aoSubir;
  final ValueChanged<int> aoAndar;

  @override
  Widget build(BuildContext context) {
    final unidade = switch (nivel) {
      NivelDoCalendario.dias => 'mês',
      NivelDoCalendario.meses => 'ano',
      NivelDoCalendario.anos => 'página de anos',
    };
    final estilo = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      color: Theme.of(context).colorScheme.onSurface,
    );
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: podeSubir
                ? TextButton.icon(
                    onPressed: aoSubir,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_drop_down_rounded),
                    label: Text(
                      titulo,
                      style: estilo,
                      semanticsLabel: nivel == NivelDoCalendario.dias
                          ? 'Escolher o mês e o ano: $titulo'
                          : 'Escolher o ano: $titulo',
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(titulo, style: estilo),
                  ),
          ),
        ),
        IconButton(
          onPressed: () => aoAndar(-1),
          tooltip: unidade == 'página de anos'
              ? 'Anos anteriores'
              : (unidade == 'mês' ? 'Mês anterior' : 'Ano anterior'),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton(
          onPressed: () => aoAndar(1),
          tooltip: unidade == 'página de anos'
              ? 'Próximos anos'
              : (unidade == 'mês' ? 'Próximo mês' : 'Próximo ano'),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

/// A grade do mês: o dia escolhido cheio na primária, hoje com borda, e até
/// três pontos por dia (vermelho no atrasado, aprovado no protótipo da #3).
class _GradeDosDias extends StatelessWidget {
  const _GradeDosDias({
    required this.mes,
    required this.escolhido,
    required this.agora,
    required this.porDia,
    required this.aoEscolher,
  });

  final DateTime mes;
  final DateTime escolhido;
  final DateTime agora;
  final Map<DateTime, List<Lembrete>> porDia;
  final ValueChanged<DateTime> aoEscolher;

  static const _iniciais = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final dias = diasDaGrade(mes);
    return Column(
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                for (final inicial in _iniciais)
                  Expanded(
                    child: Text(
                      inicial,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.textoSuave,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        for (var semana = 0; semana < dias.length ~/ 7; semana++)
          Row(
            children: [
              for (final dia in dias.skip(semana * 7).take(7))
                Expanded(child: _dia(context, dia)),
            ],
          ),
      ],
    );
  }

  Widget _dia(BuildContext context, DateTime dia) {
    final p = context.paleta;
    final doDia = porDia[dia] ?? const <Lembrete>[];
    final eEscolhido = dia == escolhido;
    final eHoje = diasEntre(agora, dia) == 0;
    final doMes = dia.month == mes.month;
    final corDaMarca = {
      Marca.atrasado: p.negativo,
      Marca.pendente: p.primaria,
      Marca.feito: p.textoSuave,
    };
    return Semantics(
      button: true,
      selected: eEscolhido,
      label: rotuloDoDiaNaGrade(dia, doDia, agora),
      child: InkWell(
        onTap: () => aoEscolher(dia),
        borderRadius: BorderRadius.circular(24),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: eEscolhido ? p.primaria : null,
                    border: eHoje && !eEscolhido
                        ? Border.all(color: p.primaria, width: 2)
                        : null,
                  ),
                  child: Text(
                    '${dia.day}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: eEscolhido
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: eEscolhido
                          ? p.primariaTexto
                          : (doMes ? p.textoForte : p.textoSuave),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final marca in marcasDoDia(doDia, agora))
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: corDaMarca[marca],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Doze botões em 4 linhas de 3: os meses do ano ou uma página de anos.
class _GradeDeEscolha extends StatelessWidget {
  const _GradeDeEscolha({
    required this.rotulos,
    required this.nomes,
    required this.escolhido,
    required this.atual,
    required this.aoEscolher,
  });

  final List<String> rotulos;

  /// O que o leitor de tela diz de cada um ("dezembro de 2026").
  final List<String> nomes;
  final int escolhido;
  final int? atual;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          for (var linha = 0; linha < 4; linha++)
            Row(
              children: [
                for (var coluna = 0; coluna < 3; coluna++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: _botao(p, linha * 3 + coluna),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _botao(Paleta p, int i) {
    final eEscolhido = i == escolhido;
    return Semantics(
      selected: eEscolhido,
      child: TextButton(
        onPressed: () => aoEscolher(i),
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: eEscolhido ? p.primaria : null,
          foregroundColor: eEscolhido ? p.primariaTexto : p.textoForte,
          side: i == atual && !eEscolhido
              ? BorderSide(color: p.primaria, width: 2)
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(rotulos[i], semanticsLabel: nomes[i]),
      ),
    );
  }
}
