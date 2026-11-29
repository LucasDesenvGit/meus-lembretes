import 'package:material_ui/material_ui.dart';

import '../compartilhado/aba.dart';
import '../lembretes/copia_de_seguranca.dart';
import '../lembretes/lembrete.dart';
import '../lembretes/repositorio_lembretes.dart';
import '../plataforma/arquivos.dart';
import '../plataforma/notificacoes/avisos.dart';

/// Ajustes (#17, aprovada na #3): os avisos (#8), a cópia de segurança
/// (#12), o que o app faz com os dados e as licenças.
class TelaAjustes extends StatelessWidget {
  const TelaAjustes({
    super.key,
    this.avisos,
    this.lembretes,
    this.agora = DateTime.now,
    this.salvarArquivo = salvarPeloSistema,
    this.escolherArquivo = escolherPeloSistema,
  });

  final Avisos? avisos;
  final RepositorioLembretes? lembretes;
  final DateTime Function() agora;
  final SalvarArquivo salvarArquivo;
  final EscolherArquivo escolherArquivo;

  @override
  Widget build(BuildContext context) {
    return Aba(
      titulo: 'Ajustes',
      filhos: [
        if (avisos != null) ...[
          const TituloDeSecao('Avisos'),
          _EstadoDosAvisos(avisos: avisos!),
        ],
        if (lembretes != null) ...[
          const TituloDeSecao('Cópia de segurança'),
          _CopiaDeSeguranca(
            lembretes: lembretes!,
            agora: agora,
            salvar: salvarArquivo,
            escolher: escolherArquivo,
          ),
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

/// Exportar e importar a cópia (#12, ADR 0008). Exportar guarda o arquivo
/// do banco onde a pessoa escolher; importar mostra quantos lembretes vêm e
/// pede confirmação no modal do app, porque trocar tudo não dá para desfazer
/// (o padrão do `docs/UI-UX.md`: o modal fica para o que não tem Desfazer).
class _CopiaDeSeguranca extends StatelessWidget {
  const _CopiaDeSeguranca({
    required this.lembretes,
    required this.agora,
    required this.salvar,
    required this.escolher,
  });

  final RepositorioLembretes lembretes;
  final DateTime Function() agora;
  final SalvarArquivo salvar;
  final EscolherArquivo escolher;

  static String _lembretes(int n) => n == 1 ? '1 lembrete' : '$n lembretes';

  Future<void> _exportar(BuildContext context) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final bytes = await bytesDaCopia(lembretes.banco);
    if (!await salvar(nomeDaCopia(agora()), bytes)) return;
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Cópia guardada. Ela tem todos os seus lembretes: guarde num '
            'lugar só seu.',
          ),
        ),
      );
  }

  Future<void> _importar(BuildContext context) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final bytes = await escolher();
    if (bytes == null) return;
    final List<Lembrete> daCopia;
    try {
      daCopia = await lembretesDaCopia(bytes);
    } on FormatException {
      mensageiro
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Esse arquivo não é uma cópia do Meus Lembretes.'),
          ),
        );
      return;
    }
    final atuais = (await lembretes.todos()).length;
    final pendentes = daCopia.where((l) => !l.concluido).length;
    if (!context.mounted) return;
    final trocar = await showDialog<bool>(
      context: context,
      builder: (contexto) {
        final cores = Theme.of(contexto).colorScheme;
        return AlertDialog(
          title: const Text('Trocar pelos lembretes da cópia?'),
          content: Text(
            'A cópia tem ${_lembretes(daCopia.length)} ($pendentes pendentes). '
            'Os ${_lembretes(atuais)} deste celular vão ser trocados por eles, '
            'e isso não dá para desfazer.',
          ),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.of(contexto).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cores.error,
                foregroundColor: cores.onError,
              ),
              onPressed: () => Navigator.of(contexto).pop(true),
              child: const Text('Trocar'),
            ),
          ],
        );
      },
    );
    if (trocar != true) return;
    await lembretes.substituirTudo(daCopia);
    mensageiro
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Cópia importada: ${_lembretes(daCopia.length)}.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.save_alt_rounded),
            title: const Text('Exportar uma cópia'),
            subtitle: const Text(
              'Guarda um arquivo com todos os lembretes onde você escolher: '
              'Drive, Downloads ou e-mail.',
            ),
            onTap: () => _exportar(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore_rounded),
            title: const Text('Importar uma cópia'),
            subtitle: const Text(
              'Troca os lembretes deste celular pelos da cópia, depois de '
              'mostrar quantos vêm.',
            ),
            onTap: () => _importar(context),
          ),
        ],
      ),
    );
  }
}
