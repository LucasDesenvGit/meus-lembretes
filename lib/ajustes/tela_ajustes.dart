import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';
import '../plataforma/notificacoes/avisos.dart';

/// Ajustes (#17, aprovada na #3): os avisos (#8), o que o app faz com os
/// dados e as licenças. A cópia de segurança (#12) entra aqui depois.
class TelaAjustes extends StatelessWidget {
  const TelaAjustes({super.key, this.avisos});

  final Avisos? avisos;

  @override
  Widget build(BuildContext context) {
    return Aba(
      titulo: 'Ajustes',
      filhos: [
        if (avisos != null) ...[
          const TituloDeSecao('Avisos'),
          _EstadoDosAvisos(avisos: avisos!),
        ],
        const TituloDeSecao('Seus dados'),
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
        const TituloDeSecao('Sobre'),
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

/// Se os avisos estão ligados e, se não, o caminho para ligar (o protótipo
/// da #3: "se a pessoa negar, o app continua funcionando e diz em Ajustes
/// como ligar"). Confere de novo quando o app volta para a frente, porque a
/// pessoa pode ter mudado nas configurações do Android.
class _EstadoDosAvisos extends StatefulWidget {
  const _EstadoDosAvisos({required this.avisos});

  final Avisos avisos;

  @override
  State<_EstadoDosAvisos> createState() => _EstadoDosAvisosState();
}

class _EstadoDosAvisosState extends State<_EstadoDosAvisos> {
  bool? _ligados;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _conferir);
    _conferir();
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _conferir() async {
    final ligados = await widget.avisos.ligados();
    if (mounted) setState(() => _ligados = ligados);
  }

  Future<void> _ligar() async {
    await widget.avisos.pedirPermissao();
    await _conferir();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_ligados) {
      null => const SizedBox(height: 72),
      true => const Card(
        child: ListTile(
          leading: Icon(Icons.notifications_active_outlined),
          title: Text('Avisos ligados'),
          subtitle: Text(
            'O celular avisa na hora de cada lembrete, mesmo com o app '
            'fechado. Os do dia todo, às 09:00.',
          ),
        ),
      ),
      false => Card(
        child: ListTile(
          leading: Icon(
            Icons.notifications_off_outlined,
            color: Theme.of(context).colorScheme.error,
          ),
          title: const Text('Avisos desligados'),
          subtitle: const Text(
            'Toque para ligar. Se o pedido não aparecer, ligue em '
            'Configurações do Android › Apps › Meus Lembretes › Notificações.',
          ),
          onTap: _ligar,
        ),
      ),
    };
  }
}
