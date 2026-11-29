import 'package:material_ui/material_ui.dart';

import 'agenda/tela_agenda.dart';
import 'ajustes/tela_ajustes.dart';
import 'lembretes/tela_hoje.dart';
import 'plataforma/tema/tema.dart';

/// O app: tema claro ou escuro, que segue o do celular, em português (#4, ADR 0002).
class MeusLembretesApp extends StatelessWidget {
  const MeusLembretesApp({super.key});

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
      home: const Inicio(),
    );
  }
}

/// As três abas na barra de baixo, sempre visíveis (NN/g, *Basic Patterns for
/// Mobile Navigation*; Material 3, *Navigation bar*: de 3 a 5 destinos).
class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (_aba) {
          0 => const TelaHoje(),
          1 => const TelaAgenda(),
          _ => const TelaAjustes(),
        },
      ),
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
