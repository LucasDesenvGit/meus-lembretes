import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

import '../plataforma/banco/banco.dart';
import '../plataforma/notificacoes/avisos.dart';
import 'hoje.dart';
import 'lembrete.dart';
import 'repeticao.dart';
import 'repositorio_lembretes.dart';

/// Os avisos dos lembretes (#8, ADR 0007). As regras são funções puras, que
/// recebem o [agora]; a ligação com o plugin fica em [manterAvisosEmDia] e em
/// [responderAoAviso].

/// A hora em que avisa o lembrete do dia todo (*julgamento próprio*, #8).
const horaDoAvisoDoDiaTodo = (horas: 9, minutos: 0);

/// Quanto o "Adiar" da notificação empurra o aviso.
const tempoDeAdiar = Duration(minutes: 10);

/// Até quantos avisos ficam agendados de uma vez: o Android de alguns
/// aparelhos recusa passar de 500 alarmes por app (README do plugin).
const limiteDeAvisos = 100;

/// Quando avisar, na hora de parede: o adiamento, se houver; senão o dia e a
/// hora do lembrete (o do dia todo às 9h). `null` para o sem data.
DateTime? quandoAvisar(Lembrete lembrete) {
  if (lembrete.adiadoPara != null) return lembrete.adiadoPara;
  final data = lembrete.data;
  if (data == null) return null;
  final hora = lembrete.hora ?? horaDoAvisoDoDiaTodo;
  return DateTime(data.year, data.month, data.day, hora.horas, hora.minutos);
}

/// O próximo aviso que ainda vai acontecer: o de [quandoAvisar] ou, no que se
/// repete e já passou, o da próxima vez (#9). Assim o "todo dia" avisa todo
/// dia, mesmo sem ninguém tocar em Concluir.
DateTime? proximoAviso(Lembrete lembrete, DateTime agora) {
  final quando = quandoAvisar(lembrete);
  final repeticao = lembrete.repeticao;
  if (quando == null || quando.isAfter(agora) || repeticao == null) {
    return quando;
  }
  final hora = lembrete.hora ?? horaDoAvisoDoDiaTodo;
  var dia = lembrete.data!;
  while (true) {
    dia = proximaDepois(repeticao, dia);
    final instante = DateTime(
      dia.year,
      dia.month,
      dia.day,
      hora.horas,
      hora.minutos,
    );
    if (instante.isAfter(agora)) return instante;
  }
}

/// Os avisos a agendar: só os que ainda vão acontecer, do mais cedo ao mais
/// tarde, até o [limite].
List<AvisoPlanejado> planoDeAvisos(
  List<Lembrete> pendentes,
  DateTime agora, {
  int limite = limiteDeAvisos,
}) {
  final futuros = [
    for (final lembrete in pendentes)
      if (lembrete.id != null)
        if (proximoAviso(lembrete, agora) case final quando?
            when quando.isAfter(agora))
          (lembrete: lembrete, quando: quando),
  ]..sort((a, b) => a.quando.compareTo(b.quando));
  return [
    for (final (:lembrete, :quando) in futuros.take(limite))
      (
        id: lembrete.id!,
        instante: quando,
        titulo: lembrete.titulo,
        texto: textoDoAviso(lembrete),
      ),
  ];
}

/// O texto embaixo do título na notificação, lida na hora em que toca:
/// "Hoje às 10:30" ou "Hoje, o dia todo", e a primeira linha da nota.
String textoDoAviso(Lembrete lembrete) {
  final quando = lembrete.hora == null
      ? 'Hoje, o dia todo'
      : 'Hoje às ${horaParaTexto(lembrete.hora!)}';
  final repeticao = lembrete.repeticao;
  final nota = lembrete.nota?.split('\n').first;
  return [
    quando,
    if (repeticao != null) textoDaRepeticao(repeticao),
    ?nota,
  ].join(' · ');
}

/// A frase da folha de criar e editar, que diz se e quando o celular avisa
/// (Nielsen 1).
String fraseDoAviso(DateTime? data, HoraDoDia? hora, DateTime agora) {
  if (data == null) return 'Sem data: fica no grupo Sem data, sem aviso.';
  final rascunho = Lembrete(
    titulo: '-',
    data: data,
    hora: hora,
    criadoEm: agora,
  );
  final quando = quandoAvisar(rascunho)!;
  final dia = rotuloDoDia(data, agora);
  if (!quando.isAfter(agora)) {
    return 'Para ${textoDoAgendamento(data, hora, agora)}: a hora já passou, sem aviso.';
  }
  return hora == null
      ? 'Para $dia, o dia todo: o celular avisa às '
            '${horaParaTexto(horaDoAvisoDoDiaTodo)}.'
      : 'O celular avisa $dia às ${horaParaTexto(hora)}.';
}

/// Mantém os avisos iguais ao banco: refaz tudo agora, a cada mudança nos
/// [lembretes] e sempre que o app volta para a frente (o dia pode ter virado
/// ou o fuso, mudado). Refazer tudo é barato: são no máximo [limiteDeAvisos].
void manterAvisosEmDia(
  RepositorioLembretes lembretes,
  Avisos avisos, {
  DateTime Function() agora = DateTime.now,
}) {
  Future<void> refazer() async {
    final pendentes = await lembretes.pendentes();
    await avisos.reagendar(
      planoDeAvisos(pendentes, agora()),
      ativos: {for (final l in pendentes) l.id!},
    );
  }

  lembretes.addListener(refazer);
  AppLifecycleListener(onResume: refazer);
  refazer();
}

/// O que fazer com o toque num botão da notificação: Concluir ou Adiar.
/// Tocar no corpo só abre o app, e não muda nada.
Future<void> responderAoAviso(
  NotificationResponse resposta,
  RepositorioLembretes lembretes,
) async {
  final id = resposta.id ?? int.tryParse(resposta.payload ?? '');
  if (id == null) return;
  switch (resposta.actionId) {
    case acaoConcluir:
      await lembretes.concluir(id);
    case acaoAdiar:
      await lembretes.adiar(id, tempoDeAdiar);
  }
}

/// Os botões da notificação com o app fechado: o Android acorda só esta
/// função, num isolate à parte, que abre o banco, grava e refaz os avisos.
@pragma('vm:entry-point')
Future<void> responderEmSegundoPlano(NotificationResponse resposta) async {
  WidgetsFlutterBinding.ensureInitialized();
  // O despachante do plugin não registra os plugins do lado Dart neste isolate.
  DartPluginRegistrant.ensureInitialized();
  final banco = await abrirBanco();
  try {
    final lembretes = RepositorioLembretes(banco);
    await responderAoAviso(resposta, lembretes);
    final pendentes = await lembretes.pendentes();
    await Avisos().reagendar(
      planoDeAvisos(pendentes, DateTime.now()),
      ativos: {for (final l in pendentes) l.id!},
    );
  } finally {
    await banco.close();
  }
}
