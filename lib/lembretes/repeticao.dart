import 'hoje.dart';
import 'lembrete.dart';

/// Como um lembrete se repete (#9). No banco, vira o texto de [paraTexto]
/// (coluna `Lembrete.Repeticao`); `null` é "não repete". Mensal e anual
/// guardam o dia-âncora: o "todo dia 31" cai no dia 30 ou 28 nos meses
/// curtos e volta ao 31 depois.
sealed class Repeticao {
  const Repeticao();

  /// O texto no banco: `dia`, `semana:1,3,5` (1 é segunda, 7 é domingo),
  /// `mes:31` ou `ano:02-29`.
  String paraTexto();

  /// O contrário de [paraTexto]; recusa o que não entende.
  static Repeticao deTexto(String texto) {
    final [tipo, ...resto] = texto.split(':');
    final valor = resto.join(':');
    try {
      return switch (tipo) {
        'dia' when valor.isEmpty => const TodoDia(),
        'semana' => TodaSemana(valor.split(',').map(int.parse).toSet()),
        'mes' => TodoMes(int.parse(valor)),
        'ano' => TodoAno(
          int.parse(valor.split('-')[0]),
          int.parse(valor.split('-')[1]),
        ),
        _ => throw FormatException('repetição desconhecida', texto),
      };
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException('repetição fora do formato', texto);
    }
  }
}

class TodoDia extends Repeticao {
  const TodoDia();

  @override
  String paraTexto() => 'dia';

  @override
  bool operator ==(Object other) => other is TodoDia;

  @override
  int get hashCode => 1;
}

class TodaSemana extends Repeticao {
  TodaSemana(Set<int> dias) : dias = Set.unmodifiable(dias) {
    if (dias.isEmpty || dias.any((d) => d < 1 || d > 7)) {
      throw ArgumentError.value(dias, 'dias', 'de 1 (segunda) a 7 (domingo)');
    }
  }

  /// Os dias da semana do `DateTime.weekday`: 1 é segunda, 7 é domingo.
  final Set<int> dias;

  @override
  String paraTexto() => 'semana:${(dias.toList()..sort()).join(',')}';

  @override
  bool operator ==(Object other) =>
      other is TodaSemana &&
      other.dias.length == dias.length &&
      other.dias.containsAll(dias);

  @override
  int get hashCode => Object.hashAllUnordered(dias);
}

class TodoMes extends Repeticao {
  TodoMes(this.dia) {
    if (dia < 1 || dia > 31) throw ArgumentError.value(dia, 'dia', 'de 1 a 31');
  }

  final int dia;

  @override
  String paraTexto() => 'mes:$dia';

  @override
  bool operator ==(Object other) => other is TodoMes && other.dia == dia;

  @override
  int get hashCode => dia;
}

class TodoAno extends Repeticao {
  TodoAno(this.mes, this.dia) {
    if (mes < 1 || mes > 12 || dia < 1 || dia > 31) {
      throw ArgumentError('dia $dia do mês $mes não existe');
    }
  }

  final int mes;
  final int dia;

  @override
  String paraTexto() =>
      'ano:${mes.toString().padLeft(2, '0')}-${dia.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is TodoAno && other.mes == mes && other.dia == dia;

  @override
  int get hashCode => Object.hash(mes, dia);
}

/// O tipo escolhido na folha; o resto (o dia-âncora) vem da data.
enum TipoDeRepeticao { nao, dia, semana, mes, ano }

/// Monta a repetição do [tipo] para um lembrete na [data]: a semanal nos
/// [diasDaSemana] (ou no dia da semana da data), a mensal e a anual com o
/// dia da data como âncora.
Repeticao? repeticaoPara(
  TipoDeRepeticao tipo,
  DateTime data, {
  Set<int> diasDaSemana = const {},
}) => switch (tipo) {
  TipoDeRepeticao.nao => null,
  TipoDeRepeticao.dia => const TodoDia(),
  TipoDeRepeticao.semana => TodaSemana(
    diasDaSemana.isEmpty ? {data.weekday} : diasDaSemana,
  ),
  TipoDeRepeticao.mes => TodoMes(data.day),
  TipoDeRepeticao.ano => TodoAno(data.month, data.day),
};

TipoDeRepeticao tipoDe(Repeticao? repeticao) => switch (repeticao) {
  null => TipoDeRepeticao.nao,
  TodoDia() => TipoDeRepeticao.dia,
  TodaSemana() => TipoDeRepeticao.semana,
  TodoMes() => TipoDeRepeticao.mes,
  TodoAno() => TipoDeRepeticao.ano,
};

/// O dia [dia] do mês, ou o último dia do mês, se ele for mais curto.
DateTime _diaOuUltimo(int ano, int mes, int dia) {
  final ultimo = DateTime(ano, mes + 1, 0).day;
  return DateTime(ano, mes, dia > ultimo ? ultimo : dia);
}

/// A vez seguinte a [atual], pela [repeticao] (só o dia; a hora fica a do
/// lembrete).
DateTime proximaDepois(Repeticao repeticao, DateTime atual) {
  final dia = DateTime(atual.year, atual.month, atual.day);
  switch (repeticao) {
    case TodoDia():
      return DateTime(dia.year, dia.month, dia.day + 1);
    case TodaSemana(:final dias):
      for (var i = 1; i <= 7; i++) {
        final candidato = DateTime(dia.year, dia.month, dia.day + i);
        if (dias.contains(candidato.weekday)) return candidato;
      }
      throw StateError('semana sem dia');
    case TodoMes(dia: final ancora):
      return _diaOuUltimo(dia.year, dia.month + 1, ancora);
    case TodoAno(:final mes, dia: final ancora):
      final esteAno = _diaOuUltimo(dia.year, mes, ancora);
      return esteAno.isAfter(dia)
          ? esteAno
          : _diaOuUltimo(dia.year + 1, mes, ancora);
  }
}

/// A próxima vez depois de concluir a vez de [atual] (#9): a seguinte, e,
/// se o lembrete estava atrasado, a primeira que não ficou para trás de hoje.
DateTime proximaOcorrencia(
  Repeticao repeticao,
  DateTime atual,
  DateTime agora,
) {
  final hoje = DateTime(agora.year, agora.month, agora.day);
  var proxima = proximaDepois(repeticao, atual);
  while (proxima.isBefore(hoje)) {
    proxima = proximaDepois(repeticao, proxima);
  }
  return proxima;
}

/// Como a repetição aparece na lista e na folha: "todo dia", "seg. a sex.",
/// "toda seg. e qua.", "todo mês no dia 10", "todo ano em 5 de mar.".
String textoDaRepeticao(Repeticao repeticao) => switch (repeticao) {
  TodoDia() => 'todo dia',
  TodaSemana(:final dias) when dias.length == 7 => 'todo dia',
  TodaSemana(:final dias)
      when dias.length == 5 && dias.containsAll({1, 2, 3, 4, 5}) =>
    'seg. a sex.',
  TodaSemana(:final dias) when dias.length == 2 && dias.containsAll({6, 7}) =>
    'todo fim de semana',
  TodaSemana(:final dias) =>
    'toda ${_juntar([for (final d in dias.toList()..sort()) semanaCurta[d - 1]])}',
  TodoMes(:final dia) => 'todo mês no dia $dia',
  TodoAno(:final mes, :final dia) =>
    'todo ano em $dia de ${mesesCurtos[mes - 1]}',
};

String _juntar(List<String> partes) => partes.length == 1
    ? partes.single
    : '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';

/// O que a barra de aviso diz ao concluir (Nielsen 1): "Concluído: Pagar a
/// luz", ou, no que se repete, quando é a próxima vez: "Feito: Tomar o
/// remédio · próximo amanhã".
String textoAoConcluir(Lembrete lembrete, DateTime agora) {
  final repeticao = lembrete.repeticao;
  final data = lembrete.data;
  if (repeticao == null || data == null) return 'Concluído: ${lembrete.titulo}';
  final proxima = proximaOcorrencia(repeticao, data, agora);
  return 'Feito: ${lembrete.titulo} · próximo ${rotuloDoDia(proxima, agora)}';
}
