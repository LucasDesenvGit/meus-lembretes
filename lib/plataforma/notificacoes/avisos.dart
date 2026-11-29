import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

/// Um aviso a agendar: o [id] é o do lembrete, e o [instante] é o momento
/// exato, já calculado da hora de parede.
typedef AvisoPlanejado = ({
  int id,
  DateTime instante,
  String titulo,
  String texto,
});

/// Os botões da notificação. O id volta no [NotificationResponse.actionId].
const acaoConcluir = 'concluir';
const acaoAdiar = 'adiar';

/// Os avisos do app, pelo `flutter_local_notifications` (#8, ADR 0007):
/// notificação local que o Android mostra na hora exata, mesmo com o app
/// fechado, com os botões Concluir e Adiar 10 min. Não sabe o que é um
/// lembrete: agenda o que recebe.
///
/// Agenda pelo instante em UTC, sem descobrir o fuso do celular: quem chama
/// refaz tudo quando o app abre ou volta, o que já cobre uma troca de fuso.
class Avisos {
  Avisos([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Se o app já ofereceu ligar as notificações nesta abertura: para não
  /// perguntar de novo a cada lembrete salvo.
  bool jaPerguntou = false;

  static const _canal = AndroidNotificationDetails(
    'lembretes',
    'Lembretes',
    channelDescription: 'O aviso na hora de cada lembrete',
    // Explícito, para não depender do ícone padrão salvo no initialize.
    icon: 'ic_notificacao',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    color: Color(0xFF6267DA),
    actions: [
      AndroidNotificationAction(
        acaoConcluir,
        'Concluir',
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        acaoAdiar,
        'Adiar 10 min',
        cancelNotification: true,
      ),
    ],
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Liga o plugin. [aoResponder] trata o toque e os botões com o app aberto;
  /// [emSegundoPlano], com o app fechado (função de topo, com
  /// `@pragma('vm:entry-point')`, que roda num isolate à parte).
  Future<void> iniciar({
    required DidReceiveNotificationResponseCallback aoResponder,
    required DidReceiveBackgroundNotificationResponseCallback emSegundoPlano,
  }) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
      ),
      onDidReceiveNotificationResponse: aoResponder,
      onDidReceiveBackgroundNotificationResponse: emSegundoPlano,
    );
  }

  /// Se a pessoa deixou o app mostrar notificações.
  Future<bool> ligados() async =>
      await _android?.areNotificationsEnabled() ?? false;

  /// Pede ao Android para mostrar notificações (Android 13 ou mais novo).
  /// Devolve se ficaram ligadas.
  Future<bool> pedirPermissao() async =>
      await _android?.requestNotificationsPermission() ?? false;

  /// Troca todos os avisos agendados pelos do [plano], e tira da barra de
  /// notificações os que não estão mais no [ativos] (concluídos ou excluídos
  /// pelo app).
  Future<void> reagendar(
    List<AvisoPlanejado> plano, {
    required Set<int> ativos,
  }) async {
    await _plugin.cancelAllPendingNotifications();
    for (final mostrada in await _plugin.getActiveNotifications()) {
      final id = mostrada.id;
      if (id != null && !ativos.contains(id)) await _plugin.cancel(id: id);
    }
    for (final aviso in plano) {
      try {
        await _plugin.zonedSchedule(
          id: aviso.id,
          title: aviso.titulo,
          body: aviso.texto,
          scheduledDate: tz.TZDateTime.from(aviso.instante.toUtc(), tz.UTC),
          notificationDetails: const NotificationDetails(android: _canal),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: '${aviso.id}',
        );
      } on ArgumentError {
        // O plugin recusa o que já passou pelo relógio dele, e o aviso pode
        // vencer entre o plano e esta chamada: pula esse e segue os outros.
      }
    }
  }
}
