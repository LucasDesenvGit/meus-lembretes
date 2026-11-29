import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'lembretes/repositorio_lembretes.dart';
import 'plataforma/banco/banco.dart';
import 'plataforma/licencas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registrarLicencas();
  final banco = await abrirBanco();
  runApp(MeusLembretesApp(lembretes: RepositorioLembretes(banco)));
}
