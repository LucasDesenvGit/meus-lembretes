import 'package:material_ui/material_ui.dart';

import '../plataforma/notificacoes/avisos.dart';
import '../plataforma/tema/paleta.dart';
import '../plataforma/voz.dart';
import 'folha_lembrete.dart';
import 'hoje.dart';
import 'leitor_de_frase.dart';
import 'lembrete.dart';
import 'repeticao.dart';
import 'repositorio_lembretes.dart';

/// Falar o lembrete (#24, épico #19): a folha ouve a frase (ou recebe a
/// frase escrita), o leitor entende, e o lembrete já fica criado, com o que
/// o app entendeu na barra de aviso e o **Desfazer** (Nielsen 1 e 3; o
/// padrão aprovado na #3). Se ficou dúvida, abre a folha de criar já
/// preenchida, para conferir (Nielsen 5).
Future<void> falarLembrete(
  BuildContext context, {
  required RepositorioLembretes lembretes,
  required DateTime Function() agora,
  required Voz voz,
  Avisos? avisos,
}) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final frase = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FolhaDeFalar(voz: voz),
  );
  if (frase == null || frase.isEmpty || !context.mounted) return;

  final lido = lerFrase(frase, agora());
  if (lido.duvidas.isNotEmpty) {
    await criarOuEditar(
      context,
      lembretes: lembretes,
      agora: agora,
      avisos: avisos,
      // Sem entender o que lembrar, a frase inteira vira o título.
      rascunho: (
        titulo: lido.titulo.isEmpty ? frase : lido.titulo,
        nota: null,
        data: lido.data,
        hora: lido.hora,
        repeticao: lido.repeticao,
      ),
      aviso:
          'Confira o que o app entendeu de “$frase”. '
          '${lido.duvidas.join(' ')}',
    );
    return;
  }

  final novo = await lembretes.criar(
    titulo: lido.titulo,
    data: lido.data,
    hora: lido.hora,
    repeticao: lido.repeticao,
  );
  mensageiro
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(textoDoQueEntendeu(novo, agora())),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => lembretes.excluir(novo.id!),
        ),
      ),
    );
  if (avisos != null && context.mounted) {
    await oferecerAvisos(context, avisos, novo, agora());
  }
}

/// O que o app entendeu, na barra de aviso: "Pagar a luz · sex., 4 de dez.
/// às 09:00", com a repetição no fim, se tiver.
String textoDoQueEntendeu(Lembrete lembrete, DateTime agora) => [
  lembrete.titulo,
  textoDoAgendamento(lembrete.data, lembrete.hora, agora),
  if (lembrete.repeticao case final repeticao?) textoDaRepeticao(repeticao),
].join(' · ');

enum _Etapa { comecando, explicando, preparando, ouvindo, parou, escrevendo }

/// A folha de falar: explica o microfone antes do pedido do Android
/// (Android, *Request runtime permissions*), mostra o que está ouvindo e,
/// sempre, o campo para escrever a frase, que passa pelo mesmo leitor.
/// Devolve a frase, ou `null` se a pessoa fechou.
class FolhaDeFalar extends StatefulWidget {
  const FolhaDeFalar({super.key, required this.voz});

  final Voz voz;

  @override
  State<FolhaDeFalar> createState() => _FolhaDeFalarState();
}

class _FolhaDeFalarState extends State<FolhaDeFalar> {
  var _etapa = _Etapa.comecando;
  var _ouvido = '';
  FalhaDaVoz? _falha;
  final _escrito = TextEditingController();
  var _entregou = false;

  @override
  void initState() {
    super.initState();
    _comecar();
  }

  @override
  void dispose() {
    if (_etapa == _Etapa.ouvindo) widget.voz.cancelar();
    _escrito.dispose();
    super.dispose();
  }

  Future<void> _comecar() async {
    final temPermissao = await widget.voz.temPermissao();
    if (!mounted) return;
    if (temPermissao) {
      await _ouvir();
    } else {
      setState(() => _etapa = _Etapa.explicando);
    }
  }

  Future<void> _ouvir() async {
    setState(() {
      _etapa = _Etapa.preparando;
      _ouvido = '';
      _falha = null;
    });
    final pronta = await widget.voz.preparar();
    if (!mounted) return;
    if (!pronta) {
      final temPermissao = await widget.voz.temPermissao();
      if (!mounted) return;
      setState(() {
        _etapa = _Etapa.parou;
        _falha = temPermissao ? FalhaDaVoz.outra : FalhaDaVoz.semPermissao;
      });
      return;
    }
    setState(() => _etapa = _Etapa.ouvindo);
    await widget.voz.ouvir(aoOuvir: _aoOuvir, aoFalhar: _aoFalhar);
  }

  void _aoOuvir(String texto, bool terminou) {
    if (!mounted || _entregou || _etapa == _Etapa.escrevendo) return;
    setState(() => _ouvido = texto);
    if (terminou && texto.trim().isNotEmpty) _entregar(texto);
  }

  void _aoFalhar(FalhaDaVoz falha) {
    if (!mounted || _entregou || _etapa != _Etapa.ouvindo) return;
    setState(() {
      _etapa = _Etapa.parou;
      _falha = falha;
    });
  }

  void _entregar(String frase) {
    final limpa = frase.trim();
    if (_entregou || limpa.isEmpty) return;
    _entregou = true;
    Navigator.of(context).pop(limpa);
  }

  /// Começou a escrever: para de ouvir, para a voz não atropelar o texto.
  void _escrevendo() {
    if (_etapa == _Etapa.escrevendo) return;
    if (_etapa == _Etapa.ouvindo) widget.voz.cancelar();
    setState(() => _etapa = _Etapa.escrevendo);
  }

  (String, String) get _textos => switch ((_etapa, _falha)) {
    (_Etapa.comecando || _Etapa.preparando, _) => (
      'Preparando o microfone…',
      '',
    ),
    (_Etapa.explicando, _) => (
      'Falar usa o microfone',
      'O Android vai pedir a permissão. O áudio vai para o reconhecimento '
          'de voz do celular (na maioria, o do Google), e o Meus Lembretes '
          'só guarda o texto.',
    ),
    (_Etapa.ouvindo, _) when _ouvido.isNotEmpty => ('“$_ouvido”', ''),
    (_Etapa.ouvindo, _) => ('Pode falar', 'Ex.: “pagar a luz sexta às 9”'),
    (_Etapa.escrevendo, _) => (
      'Escreva o lembrete',
      'Do jeito que você falaria: “pagar a luz sexta às 9”.',
    ),
    (_, FalhaDaVoz.naoOuviu) => (
      'Não ouvi nada',
      'Toque em Falar de novo, ou escreva aqui embaixo.',
    ),
    (_, FalhaDaVoz.semInternet) => (
      'O reconhecimento de voz precisa de internet',
      'Sem internet, ele só funciona com o português baixado nas '
          'configurações de voz do Android. Ou escreva aqui embaixo.',
    ),
    (_, FalhaDaVoz.semPermissao) => (
      'Sem acesso ao microfone',
      'Dá para permitir nas configurações do Android, em Apps, Meus '
          'Lembretes, Permissões. Ou escreva aqui embaixo.',
    ),
    _ => (
      'O reconhecimento de voz não funcionou',
      'Este celular pode não ter o reconhecimento de voz. Escreva aqui '
          'embaixo.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = context.paleta;
    final (titulo, explicacao) = _textos;
    final ouvindo = _etapa == _Etapa.ouvindo;
    final podeFalarDeNovo =
        (_etapa == _Etapa.parou && _falha != FalhaDaVoz.semPermissao) ||
        _etapa == _Etapa.escrevendo;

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
                      'Falar um lembrete',
                      style: tema.textTheme.titleLarge,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: ExcludeSemantics(
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ouvindo ? p.primaria : p.primariaSuave,
                  ),
                  child: Icon(
                    _falha == null ? Icons.mic_rounded : Icons.mic_off_rounded,
                    size: 40,
                    color: ouvindo ? p.primariaTexto : p.primariaForte,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Lido pelo leitor de tela a cada mudança (WCAG 4.1.3).
            Semantics(
              liveRegion: true,
              child: Text(
                titulo,
                style: tema.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
            if (explicacao.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                explicacao,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            if (_etapa == _Etapa.explicando)
              FilledButton.icon(
                onPressed: _ouvir,
                icon: const Icon(Icons.mic_rounded),
                label: const Text('Permitir o microfone'),
              )
            else if (ouvindo)
              FilledButton(
                onPressed: widget.voz.parar,
                child: const Text('Pronto'),
              )
            else if (podeFalarDeNovo)
              FilledButton.tonalIcon(
                onPressed: _ouvir,
                icon: const Icon(Icons.mic_rounded),
                label: Text(
                  _etapa == _Etapa.escrevendo ? 'Falar' : 'Falar de novo',
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _escrito,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onTap: _escrevendo,
              onChanged: (_) => _escrevendo(),
              onSubmitted: _entregar,
              decoration: InputDecoration(
                labelText: 'Ou escreva aqui',
                suffixIcon: IconButton(
                  onPressed: () => _entregar(_escrito.text),
                  tooltip: 'Criar o lembrete',
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
