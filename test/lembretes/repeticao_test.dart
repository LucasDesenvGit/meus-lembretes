import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/app.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/plano_de_avisos.dart';
import 'package:meus_lembretes/lembretes/repeticao.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import '../apoio/banco_de_teste.dart';

/// Sábado, 28/11/2026, 9h.
final agora = DateTime(2026, 11, 28, 9);

void main() {
  group('no banco, a repetição vira texto e volta', () {
    final casos = <String, Repeticao>{
      'dia': const TodoDia(),
      'semana:1,3,5': TodaSemana({5, 1, 3}),
      'mes:31': TodoMes(31),
      'ano:02-29': TodoAno(2, 29),
    };
    casos.forEach((texto, repeticao) {
      test(texto, () {
        expect(repeticao.paraTexto(), texto);
        expect(Repeticao.deTexto(texto), repeticao);
      });
    });

    for (final ruim in [
      '',
      'semana',
      'semana:8',
      'mes:0',
      'ano:13-01',
      'hora',
      'dia:2',
    ]) {
      test('recusa "$ruim"', () {
        expect(() => Repeticao.deTexto(ruim), throwsFormatException);
      });
    }
  });

  group('proximaDepois: a vez seguinte', () {
    final casos = <String, (Repeticao, DateTime, DateTime)>{
      'todo dia': (
        const TodoDia(),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      ),
      'todo dia, virando o ano': (
        const TodoDia(),
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ),
      'seg. e qua., de uma segunda': (
        TodaSemana({1, 3}),
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 2),
      ),
      'seg. e qua., de uma quarta': (
        TodaSemana({1, 3}),
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 7),
      ),
      'só sábado, de um sábado': (
        TodaSemana({6}),
        DateTime(2026, 11, 28),
        DateTime(2026, 12, 5),
      ),
      'todo mês no dia 10': (
        TodoMes(10),
        DateTime(2026, 11, 10),
        DateTime(2026, 12, 10),
      ),
      'dia 31 em fevereiro cai no 28': (
        TodoMes(31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
      ),
      'e volta ao 31 em março': (
        TodoMes(31),
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
      ),
      'dia 31 em abril cai no 30': (
        TodoMes(31),
        DateTime(2027, 3, 31),
        DateTime(2027, 4, 30),
      ),
      'dia 29 em fevereiro de ano bissexto': (
        TodoMes(29),
        DateTime(2028, 1, 29),
        DateTime(2028, 2, 29),
      ),
      'todo ano': (TodoAno(3, 5), DateTime(2026, 3, 5), DateTime(2027, 3, 5)),
      '29 de fevereiro em ano comum cai no 28': (
        TodoAno(2, 29),
        DateTime(2028, 2, 29),
        DateTime(2029, 2, 28),
      ),
      'e volta ao 29 no bissexto': (
        TodoAno(2, 29),
        DateTime(2031, 2, 28),
        DateTime(2032, 2, 29),
      ),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(proximaDepois(e.$1, e.$2), e.$3));
    });
  });

  test(
    'proximaOcorrencia: atrasado pula para a primeira que não ficou para trás',
    () {
      expect(
        proximaOcorrencia(const TodoDia(), DateTime(2026, 11, 25), agora),
        DateTime(2026, 11, 28),
      );
      expect(
        proximaOcorrencia(const TodoDia(), DateTime(2026, 11, 28), agora),
        DateTime(2026, 11, 29),
      );
      expect(
        proximaOcorrencia(TodoMes(10), DateTime(2026, 9, 10), agora),
        DateTime(2026, 12, 10),
      );
    },
  );

  group('textoDaRepeticao', () {
    final casos = <String, (Repeticao, String)>{
      'todo dia': (const TodoDia(), 'todo dia'),
      'dias úteis': (TodaSemana({1, 2, 3, 4, 5}), 'seg. a sex.'),
      'fim de semana': (TodaSemana({6, 7}), 'todo fim de semana'),
      'a semana inteira': (TodaSemana({1, 2, 3, 4, 5, 6, 7}), 'todo dia'),
      'um dia': (TodaSemana({2}), 'toda ter.'),
      'vários dias': (TodaSemana({5, 1, 3}), 'toda seg., qua. e sex.'),
      'todo mês': (TodoMes(10), 'todo mês no dia 10'),
      'todo ano': (TodoAno(3, 5), 'todo ano em 5 de mar.'),
    };
    casos.forEach((caso, e) {
      test(caso, () => expect(textoDaRepeticao(e.$1), e.$2));
    });
  });

  test('repeticaoPara usa a data como âncora', () {
    final sexta = DateTime(2026, 12, 4);
    expect(repeticaoPara(TipoDeRepeticao.nao, sexta), isNull);
    expect(repeticaoPara(TipoDeRepeticao.semana, sexta), TodaSemana({5}));
    expect(
      repeticaoPara(TipoDeRepeticao.semana, sexta, diasDaSemana: {1, 3}),
      TodaSemana({1, 3}),
    );
    expect(repeticaoPara(TipoDeRepeticao.mes, sexta), TodoMes(4));
    expect(repeticaoPara(TipoDeRepeticao.ano, sexta), TodoAno(12, 4));
  });

  test('repetição sem data não existe', () {
    expect(
      () => Lembrete(titulo: 'a', repeticao: const TodoDia(), criadoEm: agora),
      throwsArgumentError,
    );
  });

  group('no repositório', () {
    late RepositorioLembretes repo;
    setUp(() async {
      repo = RepositorioLembretes(await bancoDeTeste(), agora: () => agora);
    });

    test(
      'concluir o repetido grava a vez feita e leva o lembrete para a próxima',
      () async {
        final remedio = await repo.criar(
          titulo: 'Tomar o remédio',
          data: DateTime(2026, 11, 28),
          hora: (horas: 8, minutos: 0),
          repeticao: const TodoDia(),
        );
        final desfazer = await repo.concluir(remedio.id!);

        final depois = (await repo.buscar(remedio.id!))!;
        expect(depois.data, DateTime(2026, 11, 29));
        expect(depois.concluido, isFalse);
        expect(depois.repeticao, const TodoDia());
        final feita = (await repo.concluidos()).single;
        expect(feita.titulo, 'Tomar o remédio');
        expect(feita.data, DateTime(2026, 11, 28));
        expect(feita.repeticao, isNull, reason: 'a vez feita não se repete');

        await desfazer();
        expect(await repo.buscar(remedio.id!), remedio);
        expect(await repo.concluidos(), isEmpty);
      },
    );

    test('o Desfazer do que não se repete reabre', () async {
      final l = await repo.criar(titulo: 'A', data: DateTime(2026, 11, 28));
      final desfazer = await repo.concluir(l.id!);
      expect((await repo.buscar(l.id!))!.concluido, isTrue);
      await desfazer();
      expect((await repo.buscar(l.id!))!.concluido, isFalse);
    });

    group('desmarcar a vez feita (#38)', () {
      late Lembrete remedio;
      late Lembrete feita;
      setUp(() async {
        remedio = await repo.criar(
          titulo: 'Tomar o remédio',
          data: DateTime(2026, 11, 28),
          hora: (horas: 8, minutos: 0),
          repeticao: const TodoDia(),
        );
        await repo.concluir(remedio.id!);
        feita = (await repo.concluidos()).single;
      });

      test('a vez feita aponta para o repetido', () {
        expect(feita.origem, remedio.id);
      });

      test('traz o repetido de volta para o dia dela, e a cópia sai', () async {
        expect(await repo.reabrir(feita.id!), remedio.id);
        expect(await repo.buscar(remedio.id!), remedio);
        expect(await repo.buscar(feita.id!), isNull);
        expect(await repo.concluidos(), isEmpty);
      });

      test('sem o repetido, a própria vez feita reabre, solta', () async {
        await repo.excluir(remedio.id!);
        expect(await repo.reabrir(feita.id!), feita.id);
        final reaberta = (await repo.buscar(feita.id!))!;
        expect(reaberta.concluido, isFalse);
        expect(reaberta.origem, isNull);
      });

      test(
        'se o repetido deixou de repetir, a vez feita reabre, solta',
        () async {
          final semRepetir = (await repo.buscar(remedio.id!))!;
          await repo.salvar(
            Lembrete(
              id: semRepetir.id,
              titulo: semRepetir.titulo,
              data: semRepetir.data,
              hora: semRepetir.hora,
              criadoEm: semRepetir.criadoEm,
            ),
          );
          expect(await repo.reabrir(feita.id!), feita.id);
          expect(
            (await repo.buscar(remedio.id!))!.data,
            DateTime(2026, 11, 29),
            reason: 'não mexe no outro',
          );
        },
      );

      test('editar a vez feita não a solta do repetido', () async {
        await repo.salvar(
          Lembrete(
            id: feita.id,
            titulo: 'Remédio',
            data: feita.data,
            hora: feita.hora,
            criadoEm: feita.criadoEm,
          ),
        );
        expect((await repo.buscar(feita.id!))!.origem, remedio.id);
      });
    });

    test('a repetição vai e volta do banco e muda no salvar', () async {
      final l = await repo.criar(
        titulo: 'A',
        data: DateTime(2026, 11, 30),
        repeticao: TodaSemana({1, 3}),
      );
      expect((await repo.buscar(l.id!))!.repeticao, TodaSemana({1, 3}));
      await repo.salvar(
        Lembrete(
          id: l.id,
          titulo: 'A',
          data: l.data,
          repeticao: TodoMes(30),
          criadoEm: l.criadoEm,
        ),
      );
      expect((await repo.buscar(l.id!))!.repeticao, TodoMes(30));
    });
  });

  group('nos avisos', () {
    Lembrete remedio({DateTime? data}) => Lembrete(
      id: 1,
      titulo: 'Tomar o remédio',
      data: data ?? DateTime(2026, 11, 28),
      hora: (horas: 8, minutos: 0),
      repeticao: const TodoDia(),
      criadoEm: agora,
    );

    test(
      'o repetido que já passou avisa na próxima vez, mesmo sem concluir',
      () {
        expect(proximoAviso(remedio(), agora), DateTime(2026, 11, 29, 8));
        expect(
          proximoAviso(remedio(data: DateTime(2026, 11, 20)), agora),
          DateTime(2026, 11, 29, 8),
        );
        expect(
          planoDeAvisos([remedio()], agora).single.instante,
          DateTime(2026, 11, 29, 8),
        );
      },
    );

    test('a notificação diz que se repete', () {
      expect(textoDoAviso(remedio()), 'Hoje às 08:00 · todo dia');
    });
  });

  testWidgets(
    'na tela: criar toda seg. e qua., e concluir mostra a próxima vez',
    (tester) async {
      final repo = RepositorioLembretes(
        await tester.runAsync(bancoDeTeste) ?? (throw StateError('sem banco')),
        agora: () => agora,
      );
      tester.view.physicalSize = const Size(390 * 3, 1000 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MeusLembretesApp(lembretes: repo, agora: () => agora),
      );
      await tester.pumpAndSettle();

      Future<void> tocar(Finder alvo) async {
        await tester.ensureVisible(alvo);
        await tester.pump();
        await tester.tap(alvo);
        await tester.pumpAndSettle();
      }

      await tocar(find.text('Criar o primeiro lembrete'));
      await tester.enterText(
        find.widgetWithText(TextField, 'O que lembrar?'),
        'Academia',
      );
      await tocar(find.widgetWithText(ChoiceChip, 'Toda semana'));
      await tocar(find.widgetWithText(FilterChip, 'sáb.'));
      await tocar(find.widgetWithText(FilterChip, 'seg.'));
      await tocar(find.widgetWithText(FilterChip, 'qua.'));
      await tocar(find.widgetWithText(FilterChip, 'sáb.'));
      expect(find.textContaining('Repete toda seg. e qua.'), findsOneWidget);
      await tocar(find.text('Salvar'));

      final salvo = (await repo.pendentes()).single;
      expect(salvo.repeticao, TodaSemana({1, 3}));
      expect(find.text('toda seg. e qua.'), findsOneWidget);

      await tocar(find.byTooltip('Concluir “Academia”'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.text('Feito: Academia · próximo seg., 30 de nov.'),
        findsOneWidget,
      );
      expect(find.text('PRÓXIMOS 7 DIAS'), findsOneWidget);
    },
  );
}
