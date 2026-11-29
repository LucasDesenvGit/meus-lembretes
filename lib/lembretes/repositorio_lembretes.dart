import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'lembrete.dart';
import 'repeticao.dart';

/// Os lembretes no banco (#5): o único lugar com SQL de lembretes, sempre
/// parametrizado com `?` (ADR 0003). O [agora] vem de fora para os testes
/// passarem uma hora fixa.
///
/// Avisa quem estiver ouvindo depois de cada mudança (#6): as telas se
/// refazem sozinhas, venha a mudança de onde vier.
class RepositorioLembretes extends ChangeNotifier {
  RepositorioLembretes(this._banco, {this._agora = DateTime.now});

  final Database _banco;
  final DateTime Function() _agora;

  /// Grava um lembrete novo e o devolve com o id e a hora em que foi criado.
  Future<Lembrete> criar({
    required String titulo,
    String? nota,
    DateTime? data,
    HoraDoDia? hora,
    Repeticao? repeticao,
  }) async {
    final novo = Lembrete(
      titulo: titulo.trim(),
      nota: _semVazio(nota),
      data: data == null ? null : DateTime(data.year, data.month, data.day),
      hora: hora,
      repeticao: repeticao,
      criadoEm: _agoraSemFracao(),
    );
    final id = await _banco.insert('Lembrete', _paraLinha(novo));
    notifyListeners();
    return Lembrete(
      id: id,
      titulo: novo.titulo,
      nota: novo.nota,
      data: novo.data,
      hora: novo.hora,
      repeticao: novo.repeticao,
      criadoEm: novo.criadoEm,
    );
  }

  /// Põe de volta um lembrete excluído, com o mesmo id (o Desfazer do
  /// excluir, #6). O id não foi reaproveitado: a tabela usa AUTOINCREMENT.
  Future<void> restaurar(Lembrete lembrete) async {
    final id = lembrete.id;
    if (id == null) throw ArgumentError('lembrete sem id: use criar');
    await _banco.insert('Lembrete', {'Id': id, ..._paraLinha(lembrete)});
    notifyListeners();
  }

  /// Grava o título, a nota, a data e a hora de um lembrete que já existe.
  /// Um adiamento da notificação deixa de valer: a hora nova é a que conta.
  Future<void> salvar(Lembrete lembrete) async {
    final id = lembrete.id;
    if (id == null) throw ArgumentError('lembrete sem id: use criar');
    final linha = _paraLinha(lembrete)
      ..remove('ConcluidoEm')
      ..remove('Origem')
      ..remove('CriadoEm');
    linha['Titulo'] = lembrete.titulo.trim();
    linha['Nota'] = _semVazio(lembrete.nota);
    linha['AdiadoPara'] = null;
    await _alterarUm(id, linha);
  }

  Future<void> excluir(int id) async {
    await _banco.delete('Lembrete', where: 'Id = ?', whereArgs: [id]);
    notifyListeners();
  }

  /// Marca como feito agora e devolve o Desfazer. O que se repete (#9) não
  /// some: grava uma cópia feita, a vez feita, que aponta para ele (conta no
  /// dia e aparece nos Concluídos), e vai para a próxima vez.
  Future<Future<void> Function()> concluir(int id) async {
    final antes = await buscar(id);
    if (antes == null) throw StateError('lembrete $id não existe');
    final repeticao = antes.repeticao;
    final agora = _agoraSemFracao();
    if (repeticao == null || antes.data == null) {
      await _alterarUm(id, {
        'ConcluidoEm': instanteParaTexto(agora),
        'AdiadoPara': null,
      });
      return () => reabrir(id);
    }
    final proxima = proximaOcorrencia(repeticao, antes.data!, agora);
    late final int copia;
    await _banco.transaction((t) async {
      copia = await t.insert('Lembrete', {
        ..._paraLinha(antes),
        'ConcluidoEm': instanteParaTexto(agora),
        'AdiadoPara': null,
        'Repeticao': null,
        'Origem': id,
      });
      await t.update(
        'Lembrete',
        {'Data': dataParaTexto(proxima), 'AdiadoPara': null},
        where: 'Id = ?',
        whereArgs: [id],
      );
    });
    notifyListeners();
    return () async {
      await _banco.transaction((t) async {
        await t.delete('Lembrete', where: 'Id = ?', whereArgs: [copia]);
        await t.update(
          'Lembrete',
          {
            'Data': dataParaTexto(antes.data!),
            'AdiadoPara': antes.adiadoPara == null
                ? null
                : instanteParaTexto(antes.adiadoPara!),
          },
          where: 'Id = ?',
          whereArgs: [id],
        );
      });
      notifyListeners();
    };
  }

  /// Adia o aviso para daqui a [quanto] (o "Adiar 10 min" da notificação, #8).
  Future<void> adiar(int id, Duration quanto) => _alterarUm(id, {
    'AdiadoPara': instanteParaTexto(_agoraSemFracao().add(quanto)),
  });

  /// Volta a ficar pendente (o visto desmarcado, #38) e devolve o id do que
  /// ficou pendente. A vez feita de um que se repete (#9) volta para ele: a
  /// cópia sai e ele volta para o dia dela, se já tinha passado adiante. Sem
  /// ele (excluído ou que deixou de repetir), a própria vez feita reabre.
  Future<int> reabrir(int id) async {
    final feito = await buscar(id);
    if (feito == null) throw StateError('lembrete $id não existe');
    final dele = feito.origem == null ? null : await buscar(feito.origem!);
    if (dele == null ||
        dele.concluido ||
        dele.repeticao == null ||
        feito.data == null) {
      await _alterarUm(id, {'ConcluidoEm': null, 'Origem': null});
      return id;
    }
    await _banco.transaction((t) async {
      await t.delete('Lembrete', where: 'Id = ?', whereArgs: [id]);
      if (dele.data!.isAfter(feito.data!)) {
        await t.update(
          'Lembrete',
          {'Data': dataParaTexto(feito.data!), 'AdiadoPara': null},
          where: 'Id = ?',
          whereArgs: [dele.id],
        );
      }
    });
    notifyListeners();
    return dele.id!;
  }

  Future<Lembrete?> buscar(int id) async {
    final linhas = await _banco.query(
      'Lembrete',
      where: 'Id = ?',
      whereArgs: [id],
    );
    return linhas.isEmpty ? null : _deLinha(linhas.single);
  }

  /// Os pendentes, do mais cedo ao mais tarde: os com data primeiro (no dia,
  /// o "dia todo" antes dos com hora) e, no fim, os sem data, pela criação.
  Future<List<Lembrete>> pendentes() async {
    final linhas = await _banco.query(
      'Lembrete',
      where: 'ConcluidoEm IS NULL',
      orderBy: 'Data IS NULL, Data, Hora IS NOT NULL, Hora, CriadoEm, Id',
    );
    return linhas.map(_deLinha).toList();
  }

  /// Todos os lembretes, pendentes e feitos, com data de [de] até [ate]
  /// (inclusive), em ordem de dia e hora: o que a Agenda mostra (#10).
  Future<List<Lembrete>> doPeriodo(DateTime de, DateTime ate) async {
    final linhas = await _banco.query(
      'Lembrete',
      where: 'Data BETWEEN ? AND ?',
      whereArgs: [dataParaTexto(de), dataParaTexto(ate)],
      orderBy: 'Data, Hora IS NOT NULL, Hora, CriadoEm, Id',
    );
    return linhas.map(_deLinha).toList();
  }

  /// Todos os lembretes, pela ordem em que foram criados (a cópia, #12).
  Future<List<Lembrete>> todos() async =>
      (await _banco.query('Lembrete', orderBy: 'Id')).map(_deLinha).toList();

  /// O banco por trás do repositório, para a cópia de segurança (#12).
  Database get banco => _banco;

  /// Troca todos os lembretes pelos de uma cópia, com os mesmos ids, numa
  /// transação só (#12). Os ids deste celular não voltam a ser usados: o
  /// AUTOINCREMENT guarda o maior que já existiu.
  Future<void> substituirTudo(List<Lembrete> lembretes) async {
    await _banco.transaction((t) async {
      await t.delete('Lembrete');
      for (final lembrete in lembretes) {
        await t.insert('Lembrete', {
          'Id': lembrete.id,
          ..._paraLinha(lembrete),
        });
      }
    });
    notifyListeners();
  }

  /// Os concluídos, do mais recente ao mais antigo.
  Future<List<Lembrete>> concluidos({int limite = 200}) async {
    final linhas = await _banco.query(
      'Lembrete',
      where: 'ConcluidoEm IS NOT NULL',
      orderBy: 'ConcluidoEm DESC, Id DESC',
      limit: limite,
    );
    return linhas.map(_deLinha).toList();
  }

  Future<void> _alterarUm(int id, Map<String, Object?> valores) async {
    final alterados = await _banco.update(
      'Lembrete',
      valores,
      where: 'Id = ?',
      whereArgs: [id],
    );
    if (alterados != 1) throw StateError('lembrete $id não existe');
    notifyListeners();
  }

  DateTime _agoraSemFracao() {
    final agora = _agora();
    return DateTime(
      agora.year,
      agora.month,
      agora.day,
      agora.hour,
      agora.minute,
      agora.second,
    );
  }
}

String? _semVazio(String? texto) {
  final limpo = texto?.trim();
  return limpo == null || limpo.isEmpty ? null : limpo;
}

Map<String, Object?> _paraLinha(Lembrete l) => {
  'Titulo': l.titulo,
  'Nota': l.nota,
  'Data': l.data == null ? null : dataParaTexto(l.data!),
  'Hora': l.hora == null ? null : horaParaTexto(l.hora!),
  'ConcluidoEm': l.concluidoEm == null
      ? null
      : instanteParaTexto(l.concluidoEm!),
  'AdiadoPara': l.adiadoPara == null ? null : instanteParaTexto(l.adiadoPara!),
  'Repeticao': l.repeticao?.paraTexto(),
  'Origem': l.origem,
  'CriadoEm': instanteParaTexto(l.criadoEm),
};

Lembrete _deLinha(Map<String, Object?> linha) {
  String? texto(String coluna) => linha[coluna] as String?;
  return Lembrete(
    id: linha['Id'] as int,
    titulo: texto('Titulo')!,
    nota: texto('Nota'),
    data: texto('Data') == null ? null : textoParaData(texto('Data')!),
    hora: texto('Hora') == null ? null : textoParaHora(texto('Hora')!),
    concluidoEm: texto('ConcluidoEm') == null
        ? null
        : textoParaInstante(texto('ConcluidoEm')!),
    repeticao: texto('Repeticao') == null
        ? null
        : Repeticao.deTexto(texto('Repeticao')!),
    adiadoPara: texto('AdiadoPara') == null
        ? null
        : textoParaInstante(texto('AdiadoPara')!),
    origem: linha['Origem'] as int?,
    criadoEm: textoParaInstante(texto('CriadoEm')!),
  );
}
