import 'package:material_ui/material_ui.dart';

import 'agenda/tela_agenda.dart';
import 'ajustes/tela_ajustes.dart';
import 'lembretes/falar_lembrete.dart';
import 'lembretes/folha_lembrete.dart';
import 'lembretes/repositorio_lembretes.dart';
import 'lembretes/tela_hoje.dart';
import 'plataforma/notificacoes/avisos.dart';
import 'plataforma/tema/tema.dart';
import 'plataforma/voz.dart';

/// O app: tema claro ou escuro, que segue o do celular, em português (#4, ADR 0002).
/// Os [lembretes] e o relógio ([agora]) chegam de fora: no celular, o banco
/// do aparelho e a hora de verdade; nos testes, um banco em memória e uma
/// hora fixa. Sem os [avisos] (nos testes que não tratam deles), o app
/// funciona igual, só não oferece ligar as notificações; sem a [voz], não
/// mostra o microfone.
class MeusLembretesApp extends StatelessWidget {
  const MeusLembretesApp({
    super.key,
    required this.lembretes,
    this.agora = DateTime.now,
    this.avisos,
    this.voz,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;
  final Avisos? avisos;
  final Voz? voz;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meus Lembretes',
      debugShowCheckedModeBanner: false,
      theme: temaDoApp(Brightness.light),
      darkTheme: temaDoApp(Brightness.dark),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Inicio(
        lembretes: lembretes,
        agora: agora,
        avisos: avisos,
        voz: voz,
      ),
    );
  }
}

/// As três abas na barra de baixo, sempre visíveis (NN/g, *Basic Patterns for
/// Mobile Navigation*; Material 3, *Navigation bar*: de 3 a 5 destinos).
/// As abas ficam vivas, uma só à mostra (#37): voltar para uma aba a mostra
/// como estava, sem piscar vazia enquanto o banco responde, e com a mesma
/// rolagem (Nielsen 1, visibilidade do estado).
class Inicio extends StatefulWidget {
  const Inicio({
    super.key,
    required this.lembretes,
    required this.agora,
    this.avisos,
    this.voz,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;
  final Avisos? avisos;
  final Voz? voz;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _aba = 0;

  /// Começa escondendo o botão flutuante; a tela Hoje diz se tem lembrete.
  bool _hojeVazia = true;

  /// O dia escolhido na Agenda: o "+" de lá cria nele (#10).
  DateTime? _diaDaAgenda;

  void _criar({DateTime? diaInicial}) => criarOuEditar(
    context,
    lembretes: widget.lembretes,
    agora: widget.agora,
    avisos: widget.avisos,
    diaInicial: diaInicial,
  );

  void _falar() => falarLembrete(
    context,
    lembretes: widget.lembretes,
    agora: widget.agora,
    voz: widget.voz!,
    avisos: widget.avisos,
  );

  @override
  Widget build(BuildContext context) {
    final novoLembrete = FloatingActionButton.extended(
      heroTag: 'novo',
      onPressed: _criar,
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'Novo lembrete',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _aba,
          children: [
            TelaHoje(
              lembretes: widget.lembretes,
              agora: widget.agora,
              avisos: widget.avisos,
              aoMudarVazio: (vazia) => setState(() => _hojeVazia = vazia),
              aoFalar: widget.voz == null ? null : _falar,
            ),
            TelaAgenda(
              lembretes: widget.lembretes,
              agora: widget.agora,
              avisos: widget.avisos,
              aoEscolherDia: (dia) => _diaDaAgenda = dia,
            ),
            TelaAjustes(
              avisos: widget.avisos,
              lembretes: widget.lembretes,
              agora: widget.agora,
            ),
          ],
        ),
      ),
      // "Novo lembrete" com o texto, não só o "+" (Nielsen 6; aprovado na #3),
      // e o microfone pequeno em cima (#24, *julgamento próprio*). Na Agenda,
      // só o "+", e o lembrete começa no dia escolhido (protótipo).
      floatingActionButton: _aba == 1
          ? FloatingActionButton(
              onPressed: () => _criar(diaInicial: _diaDaAgenda),
              tooltip: 'Novo lembrete',
              child: const Icon(Icons.add_rounded),
            )
          : _aba == 0 && !_hojeVazia
          ? widget.voz == null
                ? novoLembrete
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'falar',
                        onPressed: _falar,
                        tooltip: 'Falar um lembrete',
                        child: const Icon(Icons.mic_rounded),
                      ),
                      const SizedBox(height: 12),
                      novoLembrete,
                    ],
                  )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (aba) => setState(() => _aba = aba),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Hoje',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
