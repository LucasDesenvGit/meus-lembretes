import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/plataforma/notificacoes/avisos.dart';

import '../apoio/android_falso.dart';

/// Amanhã às [horas]: o plugin confere a data com o relógio de verdade e
/// recusa o que já passou.
DateTime amanhaAs(int horas, [int minutos = 0]) {
  final hoje = DateTime.now();
  return DateTime(hoje.year, hoje.month, hoje.day + 1, horas, minutos);
}

void main() {
  late AndroidFalso android;
  setUp(() => android = AndroidFalso()..instalar());

  test(
    'reagendar troca tudo pelo plano, na hora exata, com Concluir e Adiar',
    () async {
      android.mostradas = [1, 9];
      final dezEMeia = amanhaAs(10, 30);

      await Avisos().reagendar(
        [
          (
            id: 1,
            instante: dezEMeia,
            titulo: 'Ligar para o dentista',
            texto: 'Hoje às 10:30',
          ),
          (
            id: 2,
            instante: amanhaAs(9).add(const Duration(days: 1)),
            titulo: 'Aniversário',
            texto: 'Hoje, o dia todo',
          ),
        ],
        ativos: {1, 2},
      );

      expect(android.chamadas.first.method, 'cancelAllPendingNotifications');
      expect(android.de('cancel').map((c) => (c.arguments as Map)['id']), [
        9,
      ], reason: 'tira da barra só a que não está mais pendente');
      expect(android.agendadosAgora, [1, 2]);

      final aviso = android.agendados.first;
      expect(aviso['title'], 'Ligar para o dentista');
      expect(aviso['body'], 'Hoje às 10:30');
      expect(aviso['payload'], '1');
      expect(
        aviso['timeZoneName'],
        'Etc/UTC',
        reason: 'nome IANA, que o Java do Android aceita',
      );
      expect(
        DateTime.parse('${aviso['scheduledDateTime']}Z'),
        dezEMeia.toUtc(),
        reason: 'o instante em UTC é o mesmo das 10:30 na hora do celular',
      );
      final android_ = aviso['platformSpecifics']! as Map;
      expect(android_['channelId'], 'lembretes');
      expect(android_['icon'], 'ic_notificacao');
      expect(android_['scheduleMode'], 'exactAllowWhileIdle');
      expect((android_['actions'] as List).map((a) => (a as Map)['id']), [
        acaoConcluir,
        acaoAdiar,
      ]);
    },
  );

  test('um aviso que já venceu é pulado, e os outros seguem', () async {
    await Avisos().reagendar(
      [
        (
          id: 1,
          instante: DateTime.now().subtract(const Duration(seconds: 1)),
          titulo: 'Venceu agora',
          texto: '',
        ),
        (id: 2, instante: amanhaAs(8), titulo: 'Amanhã', texto: ''),
      ],
      ativos: {1, 2},
    );
    expect(android.agendadosAgora, [2]);
  });

  test('plano vazio só cancela', () async {
    await Avisos().reagendar([], ativos: {});
    expect(android.de('cancelAllPendingNotifications'), hasLength(1));
    expect(android.agendados, isEmpty);
  });

  test('ligados e pedirPermissao devolvem o que o Android respondeu', () async {
    final avisos = Avisos();
    expect(await avisos.ligados(), isFalse);

    android.permitirAoPedir = false;
    expect(await avisos.pedirPermissao(), isFalse);

    android.permitirAoPedir = true;
    expect(await avisos.pedirPermissao(), isTrue);
    expect(await avisos.ligados(), isTrue);
  });
}
