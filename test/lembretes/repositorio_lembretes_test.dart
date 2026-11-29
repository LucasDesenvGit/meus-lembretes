import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/repositorio_lembretes.dart';

import '../apoio/banco_de_teste.dart';

/// Um relógio de teste que começa em 28/11/2026 9:30:15,5 e anda quando manda.
class Relogio {
  DateTime agora = DateTime(2026, 11, 28, 9, 30, 15, 500);
  DateTime call() => agora;
}

Future<(RepositorioLembretes, Relogio)> repositorio() async {
  final relogio = Relogio();
  return (
    RepositorioLembretes(await bancoDeTeste(), agora: relogio.call),
    relogio,
  );
}

void main() {
  testesDoAdiamento();
  testesDoDesfazerEDosAvisos();

  test(
    'criar devolve com o id e a hora de criação, e buscar devolve igual',
    () async {
      final (repo, _) = await repositorio();
      final criado = await repo.criar(
        titulo: 'Ligar para o dentista',
        nota: 'Dr. Paulo',
        data: DateTime(2026, 11, 28),
        hora: (horas: 10, minutos: 30),
      );

      expect(criado.id, isNotNull);
      expect(criado.criadoEm, DateTime(2026, 11, 28, 9, 30, 15));
      expect(criado.concluido, isFalse);
      expect(await repo.buscar(criado.id!), criado);
    },
  );

  test('criar limpa os espaços, tira a nota vazia e guarda só o dia', () async {
    final (repo, _) = await repositorio();
    final criado = await repo.criar(
      titulo: '  Pagar a luz  ',
      nota: '   ',
      data: DateTime(2026, 11, 30, 18, 45),
    );

    expect(criado.titulo, 'Pagar a luz');
    expect(criado.nota, isNull);
    expect(criado.data, DateTime(2026, 11, 30));
    expect(await repo.buscar(criado.id!), criado);
  });

  test(
    'texto com aspas e comandos SQL é gravado como está (só com ?)',
    () async {
      final (repo, _) = await repositorio();
      const titulo = "Ligar pro D'Ávila'; DROP TABLE Lembrete; --";
      final criado = await repo.criar(
        titulo: titulo,
        nota: '"; DELETE FROM Lembrete',
      );

      final buscado = await repo.buscar(criado.id!);
      expect(buscado?.titulo, titulo);
      expect(buscado?.nota, '"; DELETE FROM Lembrete');
      expect(await repo.pendentes(), hasLength(1));
    },
  );

  test(
    'salvar troca título, nota, data e hora, e mantém criação e conclusão',
    () async {
      final (repo, relogio) = await repositorio();
      final criado = await repo.criar(titulo: 'Reunião');
      relogio.agora = DateTime(2026, 11, 28, 11);
      await repo.concluir(criado.id!);

      await repo.salvar(
        Lembrete(
          id: criado.id,
          titulo: ' Reunião com a equipe ',
          nota: 'pauta no e-mail',
          data: DateTime(2026, 12, 1),
          hora: (horas: 14, minutos: 0),
          criadoEm: DateTime(2000),
        ),
      );

      final salvo = (await repo.buscar(criado.id!))!;
      expect(salvo.titulo, 'Reunião com a equipe');
      expect(salvo.nota, 'pauta no e-mail');
      expect(salvo.data, DateTime(2026, 12, 1));
      expect(salvo.hora, (horas: 14, minutos: 0));
      expect(salvo.criadoEm, criado.criadoEm);
      expect(salvo.concluidoEm, DateTime(2026, 11, 28, 11));
    },
  );

  test(
    'concluir grava a hora, e reabrir volta a pendente (o Desfazer)',
    () async {
      final (repo, relogio) = await repositorio();
      final criado = await repo.criar(titulo: 'Tomar o remédio');
      relogio.agora = DateTime(2026, 11, 28, 8, 0, 3, 250);

      await repo.concluir(criado.id!);
      expect(
        (await repo.buscar(criado.id!))!.concluidoEm,
        DateTime(2026, 11, 28, 8, 0, 3),
      );
      expect(await repo.pendentes(), isEmpty);

      await repo.reabrir(criado.id!);
      expect((await repo.buscar(criado.id!))!.concluido, isFalse);
      expect(await repo.pendentes(), hasLength(1));
    },
  );

  test(
    'excluir apaga, e o id não volta a ser usado (#8 marca o aviso com ele)',
    () async {
      final (repo, _) = await repositorio();
      final primeiro = await repo.criar(titulo: 'A');
      await repo.excluir(primeiro.id!);
      expect(await repo.buscar(primeiro.id!), isNull);

      final segundo = await repo.criar(titulo: 'B');
      expect(segundo.id, greaterThan(primeiro.id!));
    },
  );

  group('o que não existe', () {
    test('salvar sem id pede o criar', () async {
      final (repo, _) = await repositorio();
      expect(
        () => repo.salvar(Lembrete(titulo: 'A', criadoEm: DateTime(2026))),
        throwsArgumentError,
      );
    });

    for (final (nome, acao)
        in <(String, Future<void> Function(RepositorioLembretes))>[
          (
            'salvar',
            (r) => r.salvar(
              Lembrete(id: 99, titulo: 'A', criadoEm: DateTime(2026)),
            ),
          ),
          ('concluir', (r) => r.concluir(99)),
          ('reabrir', (r) => r.reabrir(99)),
        ]) {
      test('$nome um id que não existe avisa', () async {
        final (repo, _) = await repositorio();
        await expectLater(acao(repo), throwsStateError);
      });
    }
  });

  test('pendentes: com data, do mais cedo ao mais tarde; dia todo antes da hora; sem data no fim', () async {
    final (repo, relogio) = await repositorio();
    Future<void> criar(String titulo, {DateTime? data, HoraDoDia? hora}) async {
      relogio.agora = relogio.agora.add(const Duration(minutes: 1));
      await repo.criar(titulo: titulo, data: data, hora: hora);
    }

    await criar('sem data 1');
    await criar(
      'dia 30, 9h',
      data: DateTime(2026, 11, 30),
      hora: (horas: 9, minutos: 0),
    );
    await criar(
      'dia 28, 17h30',
      data: DateTime(2026, 11, 28),
      hora: (horas: 17, minutos: 30),
    );
    await criar('dia 28, dia todo', data: DateTime(2026, 11, 28));
    await criar(
      'dia 27, 18h (atrasado)',
      data: DateTime(2026, 11, 27),
      hora: (horas: 18, minutos: 0),
    );
    await criar(
      'dia 28, 10h30',
      data: DateTime(2026, 11, 28),
      hora: (horas: 10, minutos: 30),
    );
    await criar('sem data 2');
    final feito = await repo.criar(
      titulo: 'feito',
      data: DateTime(2026, 11, 28),
    );
    await repo.concluir(feito.id!);

    expect((await repo.pendentes()).map((l) => l.titulo), [
      'dia 27, 18h (atrasado)',
      'dia 28, dia todo',
      'dia 28, 10h30',
      'dia 28, 17h30',
      'dia 30, 9h',
      'sem data 1',
      'sem data 2',
    ]);
  });

  test('concluidos: do mais recente ao mais antigo, até o limite', () async {
    final (repo, relogio) = await repositorio();
    for (final titulo in ['primeiro', 'segundo', 'terceiro']) {
      final criado = await repo.criar(titulo: titulo);
      relogio.agora = relogio.agora.add(const Duration(minutes: 5));
      await repo.concluir(criado.id!);
    }
    await repo.criar(titulo: 'pendente');

    expect((await repo.concluidos()).map((l) => l.titulo), [
      'terceiro',
      'segundo',
      'primeiro',
    ]);
    expect((await repo.concluidos(limite: 2)).map((l) => l.titulo), [
      'terceiro',
      'segundo',
    ]);
  });
}

void testesDoDesfazerEDosAvisos() {
  test(
    'restaurar põe de volta o excluído, com o mesmo id e tudo igual',
    () async {
      final (repo, relogio) = await repositorio();
      final criado = await repo.criar(
        titulo: 'Pagar a luz',
        nota: 'código de barras no e-mail',
        data: DateTime(2026, 11, 30),
        hora: (horas: 9, minutos: 0),
      );
      relogio.agora = DateTime(2026, 11, 28, 10);
      await repo.concluir(criado.id!);
      final antes = (await repo.buscar(criado.id!))!;

      await repo.excluir(criado.id!);
      await repo.restaurar(antes);

      expect(await repo.buscar(criado.id!), antes);
    },
  );

  test('avisa quem está ouvindo a cada mudança, e só nelas', () async {
    final (repo, _) = await repositorio();
    var avisos = 0;
    repo.addListener(() => avisos++);

    final criado = await repo.criar(titulo: 'A');
    await repo.salvar(
      Lembrete(id: criado.id, titulo: 'B', criadoEm: criado.criadoEm),
    );
    await repo.concluir(criado.id!);
    await repo.reabrir(criado.id!);
    final antes = (await repo.buscar(criado.id!))!;
    await repo.excluir(criado.id!);
    await repo.restaurar(antes);
    expect(avisos, 6);

    await repo.pendentes();
    await repo.concluidos();
    await repo.buscar(criado.id!);
    expect(avisos, 6, reason: 'ler não avisa');
  });
}

void testesDoAdiamento() {
  test(
    'adiar grava para quando, a partir de agora; salvar e concluir desfazem',
    () async {
      final (repo, relogio) = await repositorio();
      final criado = await repo.criar(
        titulo: 'A',
        data: DateTime(2026, 11, 28),
        hora: (horas: 9, minutos: 0),
      );

      await repo.adiar(criado.id!, const Duration(minutes: 10));
      expect(
        (await repo.buscar(criado.id!))!.adiadoPara,
        DateTime(2026, 11, 28, 9, 40, 15),
      );

      final adiado = (await repo.buscar(criado.id!))!;
      await repo.salvar(
        Lembrete(
          id: adiado.id,
          titulo: 'B',
          data: adiado.data,
          hora: (horas: 11, minutos: 0),
          criadoEm: adiado.criadoEm,
        ),
      );
      expect(
        (await repo.buscar(criado.id!))!.adiadoPara,
        isNull,
        reason: 'a hora nova é a que conta',
      );

      await repo.adiar(criado.id!, const Duration(minutes: 10));
      relogio.agora = DateTime(2026, 11, 28, 9, 45);
      await repo.concluir(criado.id!);
      expect((await repo.buscar(criado.id!))!.adiadoPara, isNull);
    },
  );

  test('adiar um id que não existe avisa', () async {
    final (repo, _) = await repositorio();
    await expectLater(
      repo.adiar(99, const Duration(minutes: 10)),
      throwsStateError,
    );
  });
}
