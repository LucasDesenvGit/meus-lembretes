import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/plano_de_avisos.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';
import 'package:meus_lembretes/plataforma/notificacoes/avisos.dart';

import '../apoio/android_falso.dart';
import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h30.
final agora = DateTime(2026, 11, 28, 9, 30);

var _proximoId = 1;
Lembrete lembrete(
  String titulo, {
  DateTime? data,
  HoraDoDia? hora,
  DateTime? adiadoPara,
  String? nota,
}) => Lembrete(
  id: _proximoId++,
  titulo: titulo,
  nota: nota,
  data: data,
  hora: hora,
  adiadoPara: adiadoPara,
  criadoEm: DateTime(2026, 11, 1),
);

void main() {
  group('quandoAvisar', () {
    final casos = <String, (Lembrete, DateTime?)>{
      'na hora marcada': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 10, minutos: 30),
        ),
        DateTime(2026, 11, 28, 10, 30),
      ),
      'o do dia todo, às 9h': (
        lembrete('a', data: DateTime(2026, 11, 30)),
        DateTime(2026, 11, 30, 9),
      ),
      'adiado, na hora do adiamento': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 8, minutos: 0),
          adiadoPara: DateTime(2026, 11, 28, 9, 40),
        ),
        DateTime(2026, 11, 28, 9, 40),
      ),
      'sem data, nunca': (lembrete('a'), null),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(quandoAvisar(e.$1), e.$2));
    });
  });

  group('planoDeAvisos', () {
    test('só o que ainda vai acontecer, do mais cedo ao mais tarde', () {
      final plano = planoDeAvisos([
        lembrete(
          'amanhã 8h',
          data: DateTime(2026, 11, 29),
          hora: (horas: 8, minutos: 0),
        ),
        lembrete(
          'hoje 8h, já passou',
          data: DateTime(2026, 11, 28),
          hora: (horas: 8, minutos: 0),
        ),
        lembrete(
          'hoje 9h30, agora mesmo',
          data: DateTime(2026, 11, 28),
          hora: (horas: 9, minutos: 30),
        ),
        lembrete(
          'hoje 18h',
          data: DateTime(2026, 11, 28),
          hora: (horas: 18, minutos: 0),
        ),
        lembrete('sem data'),
        lembrete(
          'adiado para 9h40',
          data: DateTime(2026, 11, 28),
          hora: (horas: 9, minutos: 0),
          adiadoPara: DateTime(2026, 11, 28, 9, 40),
        ),
      ], agora);

      expect(plano.map((a) => a.titulo), [
        'adiado para 9h40',
        'hoje 18h',
        'amanhã 8h',
      ]);
      expect(plano.first.instante, DateTime(2026, 11, 28, 9, 40));
    });

    test('até o limite, ficando com os mais cedo', () {
      final muitos = [
        for (var dia = 1; dia <= 5; dia++)
          lembrete(
            'dia $dia',
            data: DateTime(2026, 12, dia),
            hora: (horas: 10, minutos: 0),
          ),
      ].reversed.toList();
      final plano = planoDeAvisos(muitos, agora, limite: 3);
      expect(plano.map((a) => a.titulo), ['dia 1', 'dia 2', 'dia 3']);
    });

    test('lembrete ainda sem id não entra', () {
      final semId = Lembrete(
        titulo: 'a',
        data: DateTime(2026, 12, 1),
        criadoEm: agora,
      );
      expect(planoDeAvisos([semId], agora), isEmpty);
    });
  });

  group('textoDoAviso (embaixo do título, na notificação)', () {
    final casos = <String, (Lembrete, String)>{
      'com hora': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 10, minutos: 30),
        ),
        'Hoje às 10:30',
      ),
      'dia todo': (
        lembrete('a', data: DateTime(2026, 11, 28)),
        'Hoje, o dia todo',
      ),
      'com nota (só a 1ª linha)': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 14, minutos: 0),
          nota: 'pauta no e-mail\nresto',
        ),
        'Hoje às 14:00 · pauta no e-mail',
      ),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(textoDoAviso(e.$1), e.$2));
    });
  });

  group('fraseDoAviso (na folha de criar e editar)', () {
    final casos = <String, (DateTime?, HoraDoDia?, String)>{
      'com hora': (
        DateTime(2026, 11, 28),
        (horas: 10, minutos: 30),
        'O celular avisa hoje às 10:30.',
      ),
      'dia todo': (
        DateTime(2026, 11, 30),
        null,
        'Para seg., 30 de nov., o dia todo: o celular avisa às 09:00.',
      ),
      'hora que já passou': (
        DateTime(2026, 11, 28),
        (horas: 8, minutos: 0),
        'Para hoje às 08:00: a hora já passou, sem aviso.',
      ),
      'sem data': (null, null, 'Sem data: fica no grupo Sem data, sem aviso.'),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(fraseDoAviso(e.$1, e.$2, agora), e.$3));
    });
  });

  group('com o repositório', () {
    late RepositorioLembretes repo;
    late AndroidFalso android;
    setUp(() async {
      android = AndroidFalso()..instalar();
      repo = RepositorioLembretes(await bancoDeTeste(), agora: () => agora);
    });

    test('manterAvisosEmDia refaz os avisos a cada mudança no banco', () async {
      // O plugin confere a data com o relógio de verdade: aqui, amanhã.
      final hoje = DateTime.now();
      final amanha = DateTime(hoje.year, hoje.month, hoje.day + 1);
      final antes = await repo.criar(
        titulo: 'Ligar para o dentista',
        data: amanha,
        hora: (horas: 10, minutos: 30),
      );
      manterAvisosEmDia(repo, Avisos());
      await pumpEventQueue();
      expect(android.agendadosAgora, [antes.id]);

      final depois = await repo.criar(
        titulo: 'Reunião',
        data: amanha,
        hora: (horas: 14, minutos: 0),
      );
      await pumpEventQueue();
      expect(android.agendadosAgora, [antes.id, depois.id]);

      await repo.concluir(antes.id!);
      await pumpEventQueue();
      expect(android.agendadosAgora, [depois.id], reason: 'o concluído sai');
    });

    NotificationResponse resposta(int id, String? acao) => NotificationResponse(
      notificationResponseType: acao == null
          ? NotificationResponseType.selectedNotification
          : NotificationResponseType.selectedNotificationAction,
      id: id,
      actionId: acao,
      payload: '$id',
    );

    test('o botão Concluir da notificação conclui', () async {
      final l = await repo.criar(titulo: 'A', data: DateTime(2026, 11, 28));
      await responderAoAviso(resposta(l.id!, acaoConcluir), repo);
      expect((await repo.buscar(l.id!))!.concluido, isTrue);
    });

    test(
      'o botão Adiar empurra o aviso 10 minutos, a partir de agora',
      () async {
        final l = await repo.criar(
          titulo: 'A',
          data: DateTime(2026, 11, 28),
          hora: (horas: 9, minutos: 0),
        );
        await responderAoAviso(resposta(l.id!, acaoAdiar), repo);
        final adiado = (await repo.buscar(l.id!))!;
        expect(adiado.adiadoPara, DateTime(2026, 11, 28, 9, 40));
        expect(adiado.concluido, isFalse);
        expect(
          planoDeAvisos([adiado], agora).single.instante,
          DateTime(2026, 11, 28, 9, 40),
        );
      },
    );

    test('tocar no corpo da notificação só abre o app', () async {
      final l = await repo.criar(titulo: 'A', data: DateTime(2026, 11, 28));
      await responderAoAviso(resposta(l.id!, null), repo);
      expect(await repo.buscar(l.id!), l);
    });
  });
}
