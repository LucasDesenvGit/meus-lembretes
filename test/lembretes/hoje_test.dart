import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/lembretes/hoje.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';

/// Sábado, 28/11/2026, 9h.
final agora = DateTime(2026, 11, 28, 9);

Lembrete lembrete(
  String titulo, {
  DateTime? data,
  HoraDoDia? hora,
  DateTime? concluidoEm,
}) => Lembrete(
  id: titulo.hashCode,
  titulo: titulo,
  data: data,
  hora: hora,
  concluidoEm: concluidoEm,
  criadoEm: DateTime(2026, 11, 1),
);

void main() {
  testesDoAgendamento();

  group('agruparParaHoje', () {
    test(
      'separa nos grupos, na ordem do protótipo, mantendo a ordem de cada um',
      () {
        final pendentes = [
          lembrete('anteontem', data: DateTime(2026, 11, 26)),
          lembrete(
            'ontem 18h',
            data: DateTime(2026, 11, 27),
            hora: (horas: 18, minutos: 0),
          ),
          lembrete(
            'hoje 8h (já passou)',
            data: DateTime(2026, 11, 28),
            hora: (horas: 8, minutos: 0),
          ),
          lembrete(
            'hoje 10h30',
            data: DateTime(2026, 11, 28),
            hora: (horas: 10, minutos: 30),
          ),
          lembrete('amanhã', data: DateTime(2026, 11, 29)),
          lembrete('daqui a 7 dias', data: DateTime(2026, 12, 5)),
          lembrete('daqui a 8 dias', data: DateTime(2026, 12, 6)),
          lembrete('sem data'),
        ];

        final grupos = agruparParaHoje(pendentes, agora);

        expect(
          {
            for (final g in grupos)
              g.grupo: g.lembretes.map((l) => l.titulo).toList(),
          },
          {
            GrupoDeHoje.atrasados: ['anteontem', 'ontem 18h'],
            GrupoDeHoje.hoje: ['hoje 8h (já passou)', 'hoje 10h30'],
            GrupoDeHoje.proximos: ['amanhã', 'daqui a 7 dias'],
            GrupoDeHoje.semData: ['sem data'],
          },
        );
        expect(grupos.map((g) => g.grupo), GrupoDeHoje.values);
      },
    );

    test('só devolve os grupos com algum lembrete', () {
      final grupos = agruparParaHoje([lembrete('sem data')], agora);
      expect(grupos.map((g) => g.grupo), [GrupoDeHoje.semData]);
      expect(agruparParaHoje([], agora), isEmpty);
    });

    test('o dia vira à meia-noite, não 24 horas depois', () {
      final quaseMeiaNoite = DateTime(2026, 11, 28, 23, 59);
      final grupos = agruparParaHoje([
        lembrete(
          'amanhã 0h05',
          data: DateTime(2026, 11, 29),
          hora: (horas: 0, minutos: 5),
        ),
      ], quaseMeiaNoite);
      expect(grupos.single.grupo, GrupoDeHoje.proximos);
    });
  });

  group('estaAtrasado', () {
    final casos = <String, (Lembrete, bool)>{
      'de ontem': (lembrete('a', data: DateTime(2026, 11, 27)), true),
      'de hoje, hora que já passou': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 8, minutos: 59),
        ),
        true,
      ),
      'de hoje, agora mesmo (9h)': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 9, minutos: 0),
        ),
        false,
      ),
      'de hoje, dia todo': (lembrete('a', data: DateTime(2026, 11, 28)), false),
      'de amanhã': (lembrete('a', data: DateTime(2026, 11, 29)), false),
      'sem data': (lembrete('a'), false),
    };
    casos.forEach((caso, entrada) {
      test(caso, () => expect(estaAtrasado(entrada.$1, agora), entrada.$2));
    });
  });

  group('resumoDoDia e textosDoResumo', () {
    final hoje = DateTime(2026, 11, 28);
    test('conta os de hoje pendentes e feitos, e os atrasados', () {
      final resumo = resumoDoDia(
        [
          lembrete('p1', data: hoje),
          lembrete('p2', data: hoje),
          lembrete('atrasado', data: DateTime(2026, 11, 27)),
          lembrete('amanhã', data: DateTime(2026, 11, 29)),
          lembrete('sem data'),
        ],
        [
          lembrete('feito hoje', data: hoje, concluidoEm: agora),
          lembrete(
            'feito, era de ontem',
            data: DateTime(2026, 11, 27),
            concluidoEm: agora,
          ),
        ],
        agora,
      );
      expect(resumo, (paraHoje: 2, feitosHoje: 1, atrasados: 1));
    });

    final textos = <String, (ResumoDoDia, (String, String?))>{
      'nada': (
        (paraHoje: 0, feitosHoje: 0, atrasados: 0),
        ('Nada para hoje', null),
      ),
      'tudo feito': (
        (paraHoje: 0, feitosHoje: 2, atrasados: 0),
        ('Tudo feito por hoje', null),
      ),
      'um': (
        (paraHoje: 1, feitosHoje: 0, atrasados: 0),
        ('1 lembrete para hoje', null),
      ),
      'vários e um atrasado': (
        (paraHoje: 3, feitosHoje: 1, atrasados: 1),
        ('3 lembretes para hoje', 'e 1 atrasado'),
      ),
      'só atrasados': (
        (paraHoje: 0, feitosHoje: 0, atrasados: 2),
        ('Nada para hoje', 'e 2 atrasados'),
      ),
    };
    textos.forEach((caso, entrada) {
      test(
        'frases: $caso',
        () => expect(textosDoResumo(entrada.$1), entrada.$2),
      );
    });
  });

  group('saudacao', () {
    final casos = {
      4: 'Boa noite!',
      5: 'Bom dia!',
      11: 'Bom dia!',
      12: 'Boa tarde!',
      17: 'Boa tarde!',
      18: 'Boa noite!',
      23: 'Boa noite!',
    };
    casos.forEach((hora, esperado) {
      test(
        '$hora h',
        () => expect(saudacao(DateTime(2026, 11, 28, hora)), esperado),
      );
    });
  });

  group('textos de data, como se fala (Nielsen 2)', () {
    final quando = <String, (Lembrete, String?)>{
      'hoje com hora': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 28),
          hora: (horas: 10, minutos: 30),
        ),
        '10:30',
      ),
      'hoje, dia todo': (
        lembrete('a', data: DateTime(2026, 11, 28)),
        'dia todo',
      ),
      'ontem com hora': (
        lembrete(
          'a',
          data: DateTime(2026, 11, 27),
          hora: (horas: 18, minutos: 0),
        ),
        'ontem, 18:00',
      ),
      'amanhã': (lembrete('a', data: DateTime(2026, 11, 29)), 'amanhã'),
      'outro dia': (
        lembrete('a', data: DateTime(2026, 11, 30)),
        'seg., 30 de nov.',
      ),
      'outro dia com hora': (
        lembrete(
          'a',
          data: DateTime(2026, 12, 3),
          hora: (horas: 9, minutos: 5),
        ),
        'qui., 3 de dez., 09:05',
      ),
      'outro ano': (
        lembrete('a', data: DateTime(2027, 5, 1)),
        'sáb., 1 de maio de 2027',
      ),
      'sem data': (lembrete('a'), null),
    };
    quando.forEach((caso, entrada) {
      test(
        'textoQuando: $caso',
        () => expect(textoQuando(entrada.$1, agora), entrada.$2),
      );
    });

    test('textoFeito', () {
      expect(
        textoFeito(DateTime(2026, 11, 28, 8, 0, 3), agora),
        'feito hoje, 08:00',
      );
      expect(
        textoFeito(DateTime(2026, 11, 20, 18, 30), agora),
        'feito sex., 20 de nov., 18:30',
      );
    });

    test('feitosHoje: só os concluídos hoje, na ordem em que vieram (#38)', () {
      Lembrete feito(String titulo, DateTime em) =>
          Lembrete(titulo: titulo, concluidoEm: em, criadoEm: em);
      final agoraMesmo = feito('agora', DateTime(2026, 11, 28, 8, 59));
      final cedo = feito('cedo', DateTime(2026, 11, 28, 0, 1));
      final ontem = feito('ontem', DateTime(2026, 11, 27, 23, 59));
      expect(feitosHoje([agoraMesmo, cedo, ontem], agora), [agoraMesmo, cedo]);
      expect(feitosHoje([ontem], agora), isEmpty);
    });

    test('textoFeitoAs', () {
      expect(textoFeitoAs(DateTime(2026, 11, 28, 8, 5, 3)), 'feito às 08:05');
    });

    test('textoDoDia', () {
      expect(textoDoDia(agora), 'sábado, 28 de novembro');
      expect(textoDoDia(DateTime(2026, 3, 1)), 'domingo, 1 de março');
    });

    test('diasEntre conta dias do calendário, mesmo na troca de horário', () {
      expect(
        diasEntre(DateTime(2026, 11, 28, 23, 59), DateTime(2026, 11, 29)),
        1,
      );
      expect(diasEntre(DateTime(2026, 11, 28), DateTime(2026, 11, 27, 23)), -1);
      expect(
        diasEntre(DateTime(2026, 10, 31, 12), DateTime(2026, 11, 2, 12)),
        2,
      );
      expect(diasEntre(DateTime(2026, 12, 31), DateTime(2027, 1, 1)), 1);
    });
  });
}

void testesDoAgendamento() {
  group('textoDoAgendamento (a frase da folha e da barra de aviso)', () {
    final casos = <String, (DateTime?, HoraDoDia?, String)>{
      'hoje com hora': (
        DateTime(2026, 11, 28),
        (horas: 10, minutos: 30),
        'hoje às 10:30',
      ),
      'amanhã, dia todo': (DateTime(2026, 11, 29), null, 'amanhã, o dia todo'),
      'outro dia com hora': (
        DateTime(2026, 11, 30),
        (horas: 9, minutos: 0),
        'seg., 30 de nov. às 09:00',
      ),
      'sem data': (null, null, 'sem data'),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(textoDoAgendamento(e.$1, e.$2, agora), e.$3));
    });
  });
}
