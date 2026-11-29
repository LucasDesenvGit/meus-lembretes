import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';

void main() {
  group('data no banco (AAAA-MM-DD)', () {
    final idaEVolta = <String, DateTime>{
      '2026-11-28': DateTime(2026, 11, 28),
      '2028-02-29': DateTime(2028, 2, 29),
      '0999-01-01': DateTime(999, 1, 1),
    };
    idaEVolta.forEach((texto, data) {
      test('$texto ida e volta', () {
        expect(dataParaTexto(data), texto);
        expect(textoParaData(texto), data);
      });
    });

    test('só o dia: a hora do DateTime não entra no texto', () {
      expect(dataParaTexto(DateTime(2026, 11, 28, 23, 59)), '2026-11-28');
    });

    for (final invalida in [
      '2026-02-29',
      '2026-11-31',
      '2026-13-01',
      '2026-1-5',
      '28/11/2026',
      '2026-11-28T10:00',
      '',
    ]) {
      test('recusa "$invalida"', () {
        expect(() => textoParaData(invalida), throwsFormatException);
      });
    }
  });

  group('hora no banco (HH:MM)', () {
    final idaEVolta = <String, HoraDoDia>{
      '00:00': (horas: 0, minutos: 0),
      '08:05': (horas: 8, minutos: 5),
      '23:59': (horas: 23, minutos: 59),
    };
    idaEVolta.forEach((texto, hora) {
      test('$texto ida e volta', () {
        expect(horaParaTexto(hora), texto);
        expect(textoParaHora(texto), hora);
      });
    });

    for (final invalida in ['24:00', '12:60', '8:05', '08:5', 'ab:cd', '']) {
      test('recusa "$invalida"', () {
        expect(() => textoParaHora(invalida), throwsFormatException);
      });
    }
  });

  group('instante no banco (AAAA-MM-DDTHH:MM:SS, hora local)', () {
    test('ida e volta, sem as frações de segundo', () {
      final instante = DateTime(2026, 11, 28, 9, 30, 15);
      expect(instanteParaTexto(instante), '2026-11-28T09:30:15');
      expect(
        instanteParaTexto(DateTime(2026, 11, 28, 9, 30, 15, 999)),
        '2026-11-28T09:30:15',
      );
      expect(textoParaInstante('2026-11-28T09:30:15'), instante);
      expect(textoParaInstante('2026-11-28T09:30:15').isUtc, isFalse);
    });

    for (final invalido in [
      '2026-11-28T09:30:15Z',
      '2026-11-28T09:30',
      '2026-11-28 09:30:15',
      '2026-11-28',
    ]) {
      test('recusa "$invalido"', () {
        expect(() => textoParaInstante(invalido), throwsFormatException);
      });
    }
  });

  group('Lembrete', () {
    final criadoEm = DateTime(2026, 11, 28, 9);

    test('recusa título vazio', () {
      expect(
        () => Lembrete(titulo: '  ', criadoEm: criadoEm),
        throwsArgumentError,
      );
    });

    test('recusa hora sem data', () {
      expect(
        () => Lembrete(
          titulo: 'Reunião',
          hora: (horas: 14, minutos: 0),
          criadoEm: criadoEm,
        ),
        throwsArgumentError,
      );
    });

    test('concluído é ter a hora da conclusão', () {
      expect(Lembrete(titulo: 'A', criadoEm: criadoEm).concluido, isFalse);
      expect(
        Lembrete(
          titulo: 'A',
          criadoEm: criadoEm,
          concluidoEm: criadoEm,
        ).concluido,
        isTrue,
      );
    });
  });
}
