import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';
import '../plataforma/tema/paleta.dart';
import 'folha_lembrete.dart';
import 'hoje.dart';
import 'lembrete.dart';
import 'lista.dart';
import '../plataforma/notificacoes/avisos.dart';
import 'repeticao.dart';
import 'repositorio_lembretes.dart';
import 'tela_concluidos.dart';

/// A tela inicial (#7): o resumo do dia e os grupos Atrasados, Hoje,
/// Próximos 7 dias e Sem data (Shneiderman: *overview first*). Concluir é um
/// toque; o feito vai riscado para o grupo Feitos hoje, no fim, e tocar de
/// novo no visto desmarca (#38, Nielsen 3). A barra de aviso também tem o
/// Desfazer. Os concluídos de outros dias ficam a um toque, no botão do topo
/// (*progressive disclosure*). Tocar no texto de um lembrete abre a edição
/// (#6). As regras estão em `hoje.dart`; a tela se refaz sozinha quando o
/// repositório avisa que algo mudou.
class TelaHoje extends StatefulWidget {
  const TelaHoje({
    super.key,
    required this.lembretes,
    required this.agora,
    this.avisos,
    this.aoMudarVazio,
    this.aoFalar,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;
  final Avisos? avisos;

  /// Falar um lembrete (#24); sem ele, a tela vazia só oferece criar.
  final VoidCallback? aoFalar;

  /// Avisa quando a tela fica vazia ou deixa de ficar: vazia, ela mostra o
  /// próprio botão de criar, e o botão flutuante sai (como no protótipo).
  final ValueChanged<bool>? aoMudarVazio;

  @override
  State<TelaHoje> createState() => _TelaHojeState();
}

class _TelaHojeState extends State<TelaHoje> {
  List<Lembrete>? _pendentes;
  List<Lembrete> _concluidos = const [];

  /// O que já foi dito ao [TelaHoje.aoMudarVazio]; `null` antes do 1º carregamento.
  bool? _avisouVazia;

  /// Os que acabaram de ser tocados e aparecem riscados antes de ir para os
  /// Feitos hoje. Tocar de novo nesse meio-tempo desiste de concluir.
  final _saindo = <int>{};

  /// Ao voltar para o app, a lista se refaz (o dia pode ter virado).
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _carregar);
    widget.lembretes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    widget.lembretes.removeListener(_carregar);
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final pendentes = await widget.lembretes.pendentes();
    final concluidos = await widget.lembretes.concluidos();
    if (!mounted) return;
    setState(() {
      _pendentes = pendentes;
      _concluidos = concluidos;
      // Sai daqui só o que já foi concluído: o que ainda espera os 250 ms
      // continua riscado.
      _saindo.removeWhere((id) => !pendentes.any((l) => l.id == id));
    });
    if (_vazia != _avisouVazia) {
      _avisouVazia = _vazia;
      widget.aoMudarVazio?.call(_vazia);
    }
  }

  /// Nada pendente e nada feito hoje.
  bool get _vazia {
    final pendentes = _pendentes;
    if (pendentes == null || pendentes.isNotEmpty) return false;
    final agora = widget.agora();
    return resumoDoDia(pendentes, _concluidos, agora).feitosHoje == 0 &&
        feitosHoje(_concluidos, agora).isEmpty;
  }

  Future<void> _concluir(Lembrete lembrete) async {
    final id = lembrete.id!;
    // Tocou de novo enquanto riscava: desiste, e nada foi gravado.
    if (_saindo.contains(id)) {
      setState(() => _saindo.remove(id));
      return;
    }
    final semAnimacao = MediaQuery.disableAnimationsOf(context);
    final mensageiro = ScaffoldMessenger.of(context);
    // Risca primeiro e só depois conclui: o aviso do repositório refaz a
    // lista, e o lembrete mudaria de grupo antes de a pessoa ver o risco.
    setState(() => _saindo.add(id));
    if (!semAnimacao) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted || !_saindo.contains(id)) return;
    }
    final texto = textoAoConcluir(lembrete, widget.agora());
    final desfazer = await widget.lembretes.concluir(id);
    // O que se repete continua pendente, na próxima vez: o risco sai no
    // mesmo quadro em que a lista nova chega, sem piscar.
    await _carregar();
    if (mounted) setState(() => _saindo.remove(id));
    // A barra fecha sozinha: o feito fica à mostra nos Feitos hoje, e o
    // toque no visto também desfaz (#38).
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

  /// O visto desmarcado nos Feitos hoje (#38): volta para o grupo dele, e a
  /// barra diz para onde foi (Nielsen 1), sem Desfazer: o visto está ali.
  Future<void> _reabrir(Lembrete lembrete) async {
    final mensageiro = ScaffoldMessenger.of(context);
    await widget.lembretes.reabrir(lembrete.id!);
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Voltou para os pendentes: ${lembrete.titulo}')),
      );
  }

  void _abrirConcluidos() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          TelaConcluidos(lembretes: widget.lembretes, agora: widget.agora),
    ),
  );

  void _criarOuEditar([Lembrete? existente]) => criarOuEditar(
    context,
    lembretes: widget.lembretes,
    agora: widget.agora,
    avisos: widget.avisos,
    existente: existente,
  );

  @override
  Widget build(BuildContext context) {
    final agora = widget.agora();
    final pendentes = _pendentes;
    final p = context.paleta;
    final botaoConcluidos = FilledButton.tonalIcon(
      onPressed: _abrirConcluidos,
      icon: const Icon(Icons.checklist_rounded),
      label: const Text('Concluídos'),
    );

    if (pendentes == null) {
      return Aba(
        titulo: 'Hoje',
        sobretitulo: textoDoDia(agora),
        filhos: const [],
      );
    }
    final grupos = agruparParaHoje(pendentes, agora);
    final resumo = resumoDoDia(pendentes, _concluidos, agora);

    (Color, Color) coresDo(GrupoDeHoje grupo) => switch (grupo) {
      GrupoDeHoje.atrasados => (p.negativo, p.negativoSuave),
      GrupoDeHoje.hoje => (p.primariaForte, p.primariaSuave),
      _ => (p.textoSuave, p.superficie2),
    };

    return Aba(
      sobretitulo: textoDoDia(agora),
      titulo: 'Hoje',
      acao: botaoConcluidos,
      filhos: [
        if (_vazia)
          AvisoVazio(
            icone: Icons.notifications_none_rounded,
            titulo: 'Nada para lembrar ainda',
            texto:
                'Anote o que precisa fazer e o celular avisa na hora certa, '
                'mesmo com o app fechado.',
            acao: Column(
              children: [
                FilledButton.icon(
                  onPressed: _criarOuEditar,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Criar o primeiro lembrete'),
                ),
                if (widget.aoFalar case final aoFalar?) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: aoFalar,
                    icon: const Icon(Icons.mic_rounded),
                    label: const Text('Falar um lembrete'),
                  ),
                ],
              ],
            ),
          )
        else ...[
          const SizedBox(height: 16),
          _CartaoResumo(resumo: resumo, saudacao: saudacao(agora)),
          for (final (:grupo, :lembretes) in grupos) ...[
            TituloDeSecao(
              grupo.titulo,
              cor: coresDo(grupo).$1,
              fundoDaContagem: coresDo(grupo).$2,
              contagem: lembretes.length,
            ),
            BlocoDeLinhas(
              linhas: [
                for (final lembrete in lembretes)
                  LinhaDeLembrete(
                    key: ValueKey(lembrete.id),
                    titulo: lembrete.titulo,
                    quando: textoQuando(lembrete, agora),
                    iconeQuando: lembrete.hora == null
                        ? Icons.event_outlined
                        : Icons.schedule_rounded,
                    nota: lembrete.nota?.split('\n').first,
                    repeticao: lembrete.repeticao == null
                        ? null
                        : textoDaRepeticao(lembrete.repeticao!),
                    atrasado: estaAtrasado(lembrete, agora),
                    feito: _saindo.contains(lembrete.id),
                    onAlternar: () => _concluir(lembrete),
                    onAbrir: () => _criarOuEditar(lembrete),
                  ),
              ],
            ),
          ],
          // #38: o feito hoje fica à mostra, riscado, no fim; o visto
          // desmarca (aprovado pelo autor: grupo no fim, aberto).
          if (feitosHoje(_concluidos, agora) case final feitos
              when feitos.isNotEmpty) ...[
            TituloDeSecao(
              'Feitos hoje',
              cor: p.positivo,
              fundoDaContagem: p.positivoSuave,
              contagem: feitos.length,
            ),
            BlocoDeLinhas(
              linhas: [
                for (final lembrete in feitos)
                  LinhaDeLembrete(
                    key: ValueKey(lembrete.id),
                    titulo: lembrete.titulo,
                    quando: textoFeitoAs(lembrete.concluidoEm!),
                    iconeQuando: Icons.task_alt_rounded,
                    feito: true,
                    onAlternar: () => _reabrir(lembrete),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// O cartão do topo, no degradê da marca: a saudação, quantos faltam hoje,
/// os atrasados e o anel de feitos sobre o total do dia (aprovado na #3).
class _CartaoResumo extends StatelessWidget {
  const _CartaoResumo({required this.resumo, required this.saudacao});

  final ResumoDoDia resumo;
  final String saudacao;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final (principal, detalhe) = textosDoResumo(resumo);
    final total = resumo.paraHoje + resumo.feitosHoje;
    final lado = MediaQuery.textScalerOf(context).scale(62).clamp(62.0, 124.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.destaque,
          stops: const [0, 0.55, 1],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saudacao,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.destaqueSuave,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  principal,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: p.destaqueTexto,
                  ),
                ),
                if (detalhe != null)
                  Text(
                    detalhe,
                    style: TextStyle(fontSize: 13, color: p.destaqueSuave),
                  ),
              ],
            ),
          ),
          if (total > 0) ...[
            const SizedBox(width: 16),
            Semantics(
              label: '${resumo.feitosHoje} de $total feitos hoje',
              container: true,
              excludeSemantics: true,
              // O anel cresce com a fonte do sistema, até o dobro (WCAG
              // 1.4.4), e o texto de dentro encolhe se ainda não couber.
              child: SizedBox.square(
                dimension: lado,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: lado,
                      child: CircularProgressIndicator(
                        value: resumo.feitosHoje / total,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        color: p.primaria,
                        backgroundColor: p.destaqueTexto.withValues(
                          alpha: 0.14,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${resumo.feitosHoje}/$total',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: p.destaqueTexto,
                              ),
                            ),
                            Text(
                              'feitos',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: p.destaqueSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
