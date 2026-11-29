import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'lembretes/plano_de_avisos.dart';
import 'lembretes/repositorio_lembretes.dart';
import 'plataforma/banco/banco.dart';
import 'plataforma/licencas.dart';
import 'plataforma/notificacoes/avisos.dart';
import 'plataforma/voz.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registrarLicencas();
  final lembretes = RepositorioLembretes(await abrirBanco());

  // Os avisos (#8, ADR 0007): os botões da notificação com o app aberto
  // gravam pelo mesmo repositório, e a tela se refaz sozinha.
  final avisos = Avisos();
  await avisos.iniciar(
    aoResponder: (resposta) => responderAoAviso(resposta, lembretes),
    emSegundoPlano: responderEmSegundoPlano,
  );
  manterAvisosEmDia(lembretes, avisos);

  runApp(
    MeusLembretesApp(lembretes: lembretes, avisos: avisos, voz: VozDoCelular()),
  );
}
