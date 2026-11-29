import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/agenda/calendario.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
final agora = DateTime(2026, 11, 28, 9);

var _id = 1;
Lembrete lembrete({DateTime? data, HoraDoDia? hora, bool feito = false}) =>
    Lembrete(
      id: _id++,
      titulo: 'L',
      data: data,
      hora: hora,
      concluidoEm: feito ? agora : null,
      criadoEm: DateTime(2026, 11, 1),
    );

void main() {
  group('diasDaGrade: semanas inteiras, de domingo a sábado', () {
    final casos = <String, (DateTime, DateTime, DateTime, int)>{
      'novembro de 2026 começa num domingo': (
        DateTime(2026, 11),
        DateTime(2026, 11, 1),
        DateTime(2026, 12, 5),
        35,
      ),
      'fevereiro de 2026 cabe em 4 semanas': (
        DateTime(2026, 2),
        DateTime(2026, 2, 1),
        DateTime(2026, 2, 28),
        28,
      ),
      'agosto de 2026 começa num sábado: 6 semanas': (
        DateTime(2026, 8),
        DateTime(2026, 7, 26),
        DateTime(2026, 9, 5),
        42,
      ),
      'dezembro de 2026 vira o ano': (
        DateTime(2026, 12, 15),
        DateTime(2026, 11, 29),
        DateTime(2027, 1, 2),
        35,
      ),
    };
    casos.forEach((caso, e) {
      test(caso, () {
        final dias = diasDaGrade(e.$1);
        expect(dias.first, e.$2);
        expect(dias.last, e.$3);
        expect(dias, hasLength(e.$4));
        expect(dias.first.weekday, DateTime.sunday);
        expect(dias.last.weekday, DateTime.saturday);
      });
    });
  });

  test('textoDoMes', () {
    expect(textoDoMes(DateTime(2026, 11, 28)), 'novembro de 2026');
    expect(textoDoMes(DateTime(2027, 3)), 'março de 2027');
  });

  test('inicioDaPaginaDeAnos: páginas de 12 anos a partir de 1900', () {
    expect(inicioDaPaginaDeAnos(1900), 1900);
    expect(inicioDaPaginaDeAnos(2026), 2020);
    expect(inicioDaPaginaDeAnos(2031), 2020);
    expect(inicioDaPaginaDeAnos(2032), 2032);
  });

  test('marcasDoDia: atrasado, pendente ou feito, até três', () {
    final ontem = DateTime(2026, 11, 27);
    expect(
      marcasDoDia([
        lembrete(data: ontem),
        lembrete(data: ontem, feito: true),
      ], agora),
      [Marca.atrasado, Marca.feito],
    );
    expect(
      marcasDoDia([
        for (var i = 0; i < 5; i++) lembrete(data: DateTime(2026, 11, 30)),
      ], agora),
      [Marca.pendente, Marca.pendente, Marca.pendente],
    );
  });

  test('resumoDoDiaNaAgenda', () {
    final dia = DateTime(2026, 11, 28);
    expect(resumoDoDiaNaAgenda([]), 'Nada neste dia');
    expect(resumoDoDiaNaAgenda([lembrete(data: dia)]), '1 lembrete');
    expect(
      resumoDoDiaNaAgenda([
        lembrete(data: dia),
        lembrete(data: dia, feito: true),
        lembrete(data: dia),
        lembrete(data: dia),
      ]),
      '4 lembretes · 1 feito',
    );
    expect(
      resumoDoDiaNaAgenda([
        lembrete(data: dia, feito: true),
        lembrete(data: dia, feito: true),
      ]),
      '2 lembretes · 2 feitos',
    );
  });

  test('rotuloDoDiaNaGrade, o que o leitor de tela diz', () {
    final hoje = DateTime(2026, 11, 28);
    expect(
      rotuloDoDiaNaGrade(DateTime(2026, 11, 3), [], agora),
      '3 de novembro',
    );
    expect(
      rotuloDoDiaNaGrade(hoje, [
        lembrete(data: hoje, hora: (horas: 8, minutos: 0)),
        lembrete(data: hoje, hora: (horas: 10, minutos: 0)),
      ], agora),
      '28 de novembro, hoje, 2 lembretes, 1 atrasado',
    );
  });

  test('porDia separa a lista do período por dia', () {
    final a = lembrete(data: DateTime(2026, 11, 28));
    final b = lembrete(data: DateTime(2026, 11, 28));
    final c = lembrete(data: DateTime(2026, 11, 30));
    expect(porDia([a, b, c]), {
      DateTime(2026, 11, 28): [a, b],
      DateTime(2026, 11, 30): [c],
    });
  });

  test(
    'doPeriodo traz pendentes e feitos com data no período, em ordem',
    () async {
      final repo = RepositorioLembretes(
        await bancoDeTeste(),
        agora: () => agora,
      );
      await repo.criar(titulo: 'antes', data: DateTime(2026, 10, 31));
      await repo.criar(
        titulo: 'dia 1, 10h',
        data: DateTime(2026, 11, 1),
        hora: (horas: 10, minutos: 0),
      );
      final feito = await repo.criar(
        titulo: 'dia 1, dia todo',
        data: DateTime(2026, 11, 1),
      );
      await repo.concluir(feito.id!);
      await repo.criar(titulo: 'último dia', data: DateTime(2026, 12, 5));
      await repo.criar(titulo: 'depois', data: DateTime(2026, 12, 6));
      await repo.criar(titulo: 'sem data');

      final doPeriodo = await repo.doPeriodo(
        DateTime(2026, 11, 1),
        DateTime(2026, 12, 5),
      );
      expect(doPeriodo.map((l) => l.titulo), [
        'dia 1, dia todo',
        'dia 1, 10h',
        'último dia',
      ]);
    },
  );
}
