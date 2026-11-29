import 'lembrete.dart';
import 'repeticao.dart';

/// O leitor de frases (#21, #22 e #23; épico #19): "me lembra de pagar a luz
/// sexta às nove" vira um lembrete com título, dia, hora e repetição. Só
/// Dart, sem pacote e sem internet. As palavras ficam nas tabelas `const` do
/// fim do arquivo: palavra nova é uma linha na tabela e uma frase no corpus
/// (`test/lembretes/leitor_de_frase_test.dart`).
///
/// Como lê: separa a frase em palavras, normaliza cada uma (minúsculas, sem
/// acento), procura a repetição, depois a data e a hora, marcando as palavras
/// que usou; o que sobra, sem os gatilhos ("me lembra de"), vira o título.

/// O que o leitor entendeu. [duvidas] diz o que não ficou claro (duas datas,
/// duas horas, nada para lembrar): a tela abre a folha para a pessoa conferir.
typedef LembreteFalado = ({
  String titulo,
  DateTime? data,
  HoraDoDia? hora,
  Repeticao? repeticao,
  List<String> duvidas,
});

/// As horas dos períodos ditos sem hora (*julgamento próprio*, spike #20).
const horaDeCedo = (horas: 7, minutos: 0);
const horaDaManha = (horas: 9, minutos: 0);
const horaDoAlmoco = (horas: 12, minutos: 0);
const horaDaTarde = (horas: 15, minutos: 0);
const horaDoFimDaTarde = (horas: 18, minutos: 0);
const horaDaNoite = (horas: 20, minutos: 0);

/// Lê a frase inteira (#23).
LembreteFalado lerFrase(String frase, DateTime agora) {
  final texto = _Texto(frase);
  final hoje = _dia(agora);
  final lida = _lerRepeticao(texto);
  final quando = _lerQuando(texto, agora, comRepeticao: lida != null);
  final duvidas = [...quando.duvidas];

  var data = quando.data;
  // "toda noite" sem hora dita: a hora da noite.
  final hora = quando.hora ?? lida?.hora;
  Repeticao? repeticao;
  if (lida != null) {
    repeticao = lida.montar(data ?? hoje);
    if (data == null) {
      // Sem data, a primeira vez que cai a partir de hoje (e, se a hora de
      // hoje já passou, a seguinte).
      data = _primeiraVez(repeticao, hoje);
      if (hora != null && !_instante(data, hora).isAfter(agora)) {
        data = proximaDepois(repeticao, data);
      }
    }
  }
  if (_repeticoesQueOAppNaoFaz.any(texto.sobrou)) {
    duvidas.add('O app não faz essa repetição.');
  }

  final titulo = _titulo(texto);
  if (titulo.isEmpty) duvidas.add('Faltou o que lembrar.');
  return (
    titulo: titulo,
    data: data,
    hora: data == null ? null : hora,
    repeticao: repeticao,
    duvidas: duvidas,
  );
}

/// Só a data e a hora de uma frase (#21), com os trechos que usou.
({DateTime? data, HoraDoDia? hora, List<String> duvidas, List<String> trechos})
lerQuando(String frase, DateTime agora) {
  final texto = _Texto(frase);
  final quando = _lerQuando(texto, agora, comRepeticao: false);
  return (
    data: quando.data,
    hora: quando.hora,
    duvidas: quando.duvidas,
    trechos: texto.trechosUsados(),
  );
}

/// Só a repetição de uma frase (#22), montada para um lembrete no dia
/// [ancora], com os trechos que usou.
({Repeticao? repeticao, List<String> trechos}) lerRepeticao(
  String frase, {
  required DateTime ancora,
}) {
  final texto = _Texto(frase);
  final lida = _lerRepeticao(texto);
  return (repeticao: lida?.montar(ancora), trechos: texto.trechosUsados());
}

// ---------------------------------------------------------------------------
// O texto, em palavras

class _Texto {
  _Texto(String frase) {
    for (final pedaco in frase.trim().split(RegExp(r'\s+'))) {
      final normal = _normalizar(pedaco);
      if (normal.isEmpty) continue;
      originais.add(pedaco);
      normais.add(normal);
    }
    // "por favor" não é parte de nada.
    for (var i = 0; i < tamanho; i++) {
      if (sequencia(i, const ['por', 'favor'])) usar(i, i + 2);
    }
  }

  final originais = <String>[];
  final normais = <String>[];
  final usados = <int>{};

  int get tamanho => normais.length;

  /// A palavra normalizada em [i], se existe e ainda não foi usada.
  String? n(int i) =>
      i >= 0 && i < normais.length && !usados.contains(i) ? normais[i] : null;

  bool sequencia(int i, List<String> palavras) {
    for (var k = 0; k < palavras.length; k++) {
      if (n(i + k) != palavras[k]) return false;
    }
    return true;
  }

  void usar(int de, int ate) {
    for (var i = de; i < ate; i++) {
      usados.add(i);
    }
  }

  /// Se as [palavras], em seguida, ficaram sem uso em algum lugar.
  bool sobrou(List<String> palavras) =>
      [for (var i = 0; i < tamanho; i++) i].any((i) => sequencia(i, palavras));

  List<String> trechosUsados() {
    final trechos = <String>[];
    var atual = <String>[];
    for (var i = 0; i <= tamanho; i++) {
      if (i < tamanho && usados.contains(i)) {
        atual.add(originais[i]);
      } else if (atual.isNotEmpty) {
        trechos.add(_semPontuacaoNasPontas(atual.join(' ')));
        atual = [];
      }
    }
    return trechos;
  }
}

const _semAcento = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', //
  'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ü': 'u', 'ç': 'c',
};

String _normalizar(String palavra) {
  final s = _semPontuacaoNasPontas(palavra.toLowerCase())
      .split('')
      .map((c) => _semAcento[c] ?? c)
      .join();
  return switch (s) {
    'meio-dia' => 'meiodia',
    'meia-noite' => 'meianoite',
    _ when s.endsWith('-feira') => s.substring(0, s.length - 6),
    _ when s.endsWith('-feiras') => s.substring(0, s.length - 7),
    _ => s,
  };
}

String _semPontuacaoNasPontas(String texto) =>
    texto.replaceAll(RegExp(r'^[\s,.;:!?"()\-]+|[\s,.;:!?"()\-]+$'), '');

DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _maisDias(DateTime d, int dias) =>
    DateTime(d.year, d.month, d.day + dias);

/// O mesmo dia, [meses] depois; o último dia do mês, se ele for mais curto.
DateTime _maisMeses(DateTime d, int meses) {
  final ultimo = DateTime(d.year, d.month + meses + 1, 0).day;
  return DateTime(d.year, d.month + meses, d.day > ultimo ? ultimo : d.day);
}

DateTime _instante(DateTime dia, HoraDoDia hora) =>
    DateTime(dia.year, dia.month, dia.day, hora.horas, hora.minutos);

// ---------------------------------------------------------------------------
// Números, por extenso ou em algarismos

/// O número que começa em [i] e quantas palavras ele usa.
(int, int)? _numero(_Texto t, int i) {
  final palavra = t.n(i);
  if (palavra == null) return null;
  final digitos = int.tryParse(palavra);
  if (digitos != null) return (digitos, 1);
  final dezena = _dezenas[palavra];
  if (dezena != null) {
    final unidade = _unidades[t.n(i + 2)];
    if (t.n(i + 1) == 'e' && unidade != null && unidade < 10) {
      return (dezena + unidade, 3);
    }
    return (dezena, 1);
  }
  final unidade = _unidades[palavra];
  return unidade == null ? null : (unidade, 1);
}

/// "9h", "9h30", "21:30", "15:30h": a hora numa palavra só.
HoraDoDia? _horaCompacta(String? palavra) {
  if (palavra == null) return null;
  final m = RegExp(r'^(\d{1,2})(?:h|hs|hrs|:)(\d{2})?(?:h|hs|min)?$')
      .firstMatch(palavra);
  if (m == null) return null;
  final horas = int.parse(m[1]!);
  final minutos = int.tryParse(m[2] ?? '') ?? 0;
  return horas <= 23 && minutos <= 59 ? (horas: horas, minutos: minutos) : null;
}

// ---------------------------------------------------------------------------
// Título

String _titulo(_Texto t) {
  var sobra = [
    for (var i = 0; i < t.tamanho; i++)
      if (!t.usados.contains(i)) (t.originais[i], t.normais[i]),
  ];
  // Tira do começo os gatilhos e as palavras de ligação, até não ter mais.
  var mudou = true;
  while (mudou && sobra.isNotEmpty) {
    mudou = false;
    if (_ligacoesNoComeco.contains(sobra.first.$2)) {
      sobra = sobra.sublist(1);
      mudou = true;
      continue;
    }
    for (final gatilho in _gatilhos) {
      final palavras = gatilho.split(' ');
      if (palavras.length > sobra.length) continue;
      var igual = true;
      for (var k = 0; k < palavras.length; k++) {
        if (sobra[k].$2 != palavras[k]) igual = false;
      }
      if (igual) {
        sobra = sobra.sublist(palavras.length);
        mudou = true;
        break;
      }
    }
  }
  while (sobra.isNotEmpty && _ligacoesNoFim.contains(sobra.last.$2)) {
    sobra.removeLast();
  }
  final titulo = _semPontuacaoNasPontas(sobra.map((p) => p.$1).join(' '));
  if (titulo.isEmpty) return '';
  return titulo[0].toUpperCase() + titulo.substring(1);
}

// ---------------------------------------------------------------------------
// Repetição (#22)

/// A repetição lida; o que faltar (o dia da semana, o dia do mês) vem da
/// data do lembrete. [hora] é a do período ("toda noite"), se não disser outra.
class _RepeticaoLida {
  _RepeticaoLida(
    this.tipo, {
    this.dias = const {},
    this.diaDoMes,
    this.mes,
    this.hora,
  });

  final TipoDeRepeticao tipo;
  final Set<int> dias;
  final int? diaDoMes;
  final int? mes;
  final HoraDoDia? hora;

  Repeticao montar(DateTime ancora) => switch (tipo) {
    TipoDeRepeticao.mes => TodoMes(diaDoMes ?? ancora.day),
    TipoDeRepeticao.ano => TodoAno(mes ?? ancora.month, diaDoMes ?? ancora.day),
    _ => repeticaoPara(tipo, ancora, diasDaSemana: dias)!,
  };
}

_RepeticaoLida? _lerRepeticao(_Texto t) {
  for (var i = 0; i < t.tamanho; i++) {
    final palavra = t.n(i);
    if (palavra == null) continue;
    final todo = palavra == 'todo' || palavra == 'toda';
    final todos =
        t.sequencia(i, const ['todos', 'os']) ||
        t.sequencia(i, const ['todas', 'as']);
    final lida =
        _diaDoMesRepetido(t, i, todo) ??
        _mensalOuAnual(t, i, todo, todos) ??
        _todoDia(t, i) ??
        _jeitoDaSemana(t, i) ??
        _semanal(t, i, todo, todos) ??
        _diasDaSemanaRepetidos(t, i, todo, todos);
    if (lida != null) return lida;
  }
  return null;
}

/// "todo dia 10", "dia 10 de cada mês", "todo dia 5 de março", "todo 12 de
/// junho".
_RepeticaoLida? _diaDoMesRepetido(_Texto t, int i, bool todo) {
  final j = todo && t.n(i + 1) == 'dia'
      ? i + 2
      : todo || t.n(i) == 'dia'
      ? i + 1
      : null;
  if (j == null) return null;
  final numero = _numero(t, j);
  if (numero == null) return null;
  final (dia, tamanho) = numero;
  if (dia < 1 || dia > 31) return null;
  final fim = j + tamanho;
  final mes = t.n(fim) == 'de' ? _meses[t.n(fim + 1)] : null;
  if (todo && mes != null) {
    t.usar(i, fim + 2);
    return _RepeticaoLida(TipoDeRepeticao.ano, diaDoMes: dia, mes: mes);
  }
  final deCadaMes =
      t.sequencia(fim, const ['de', 'cada', 'mes']) ||
      t.sequencia(fim, const ['de', 'todo', 'mes']);
  final comDia = j == i + 2 || t.n(i) == 'dia';
  if ((todo && comDia) || deCadaMes) {
    t.usar(i, deCadaMes ? fim + 3 : fim);
    return _RepeticaoLida(TipoDeRepeticao.mes, diaDoMes: dia);
  }
  return null;
}

/// "todo mês" ("todos os meses", "mensalmente"), com "no dia 10" ou não;
/// "todo ano" ("todos os anos", "anualmente").
_RepeticaoLida? _mensalOuAnual(_Texto t, int i, bool todo, bool todos) {
  final mensal = _tamanhoDoJeito(
    t,
    i,
    todo,
    todos,
    'mes',
    'meses',
    'mensalmente',
  );
  if (mensal > 0) {
    var fim = i + mensal;
    int? dia;
    for (final antes in const [
      ['no', 'dia'],
      ['dia'],
    ]) {
      if (!t.sequencia(fim, antes)) continue;
      if (_numero(t, fim + antes.length) case (final n, final tamanho)) {
        dia = n;
        fim += antes.length + tamanho;
        break;
      }
    }
    t.usar(i, fim);
    return _RepeticaoLida(TipoDeRepeticao.mes, diaDoMes: dia);
  }
  final anual = _tamanhoDoJeito(t, i, todo, todos, 'ano', 'anos', 'anualmente');
  if (anual > 0) {
    t.usar(i, i + anual);
    return _RepeticaoLida(TipoDeRepeticao.ano);
  }
  return null;
}

/// "todo dia", "todos os dias", "diariamente" (mas não "todo dia útil");
/// "toda noite", "todas as manhãs".
_RepeticaoLida? _todoDia(_Texto t, int i) {
  for (final (jeito, hora) in _jeitosDeTodoDia) {
    final palavras = jeito.split(' ');
    final depois = t.n(i + palavras.length);
    if (t.sequencia(i, palavras) && depois != 'util' && depois != 'uteis') {
      t.usar(i, i + palavras.length);
      return _RepeticaoLida(TipoDeRepeticao.dia, hora: hora);
    }
  }
  return null;
}

/// "nos dias úteis", "todo fim de semana", "nos fins de semana".
_RepeticaoLida? _jeitoDaSemana(_Texto t, int i) {
  for (final (jeito, dias, soComTodo) in _jeitosDeSemana) {
    final palavras = jeito.split(' ');
    if (!t.sequencia(i, palavras)) continue;
    var de = i;
    if (t.n(i - 1) == 'todo' || t.n(i - 1) == 'toda') {
      de = i - 1;
    } else if (t.sequencia(i - 2, const ['todos', 'os']) ||
        t.sequencia(i - 2, const ['todas', 'as'])) {
      de = i - 2;
    } else if (soComTodo) {
      continue;
    } else if (_antesDoPlural.contains(t.n(i - 1))) {
      de = i - 1;
    }
    t.usar(de, i + palavras.length);
    return _RepeticaoLida(TipoDeRepeticao.semana, dias: dias);
  }
  return null;
}

/// "toda semana" ("todas as semanas", "semanalmente"), com "na terça" ou não.
_RepeticaoLida? _semanal(_Texto t, int i, bool todo, bool todos) {
  final tamanho = _tamanhoDoJeito(
    t,
    i,
    todo,
    todos,
    'semana',
    'semanas',
    'semanalmente',
  );
  if (tamanho == 0) return null;
  var fim = i + tamanho;
  final antes = {'na', 'no', ..._antesDoPlural}.contains(t.n(fim));
  final (dias, fimDosDias, _, _) = _diasEmSequencia(t, antes ? fim + 1 : fim);
  if (dias.isNotEmpty) fim = fimDosDias;
  t.usar(i, fim);
  return _RepeticaoLida(TipoDeRepeticao.semana, dias: dias);
}

/// "toda segunda e quarta", "às terças e quintas", "de segunda a sexta".
_RepeticaoLida? _diasDaSemanaRepetidos(_Texto t, int i, bool todo, bool todos) {
  final palavra = t.n(i);
  final j = todo
      ? i + 1
      : todos
      ? i + 2
      : _antesDoPlural.contains(palavra)
      ? i + 1
      : i;
  final (dias, fim, plural, intervalo) = _diasEmSequencia(t, j);
  final repete = palavra == 'de'
      ? intervalo
      : todo || todos || plural || intervalo;
  if (dias.isEmpty || !repete) return null;
  t.usar(i, fim);
  return _RepeticaoLida(TipoDeRepeticao.semana, dias: dias);
}

/// Quantas palavras tem "todo mês", "todos os meses" ou "mensalmente" em [i]
/// (zero se não tem).
int _tamanhoDoJeito(
  _Texto t,
  int i,
  bool todo,
  bool todos,
  String singular,
  String plural,
  String adverbio,
) {
  if (todo && t.n(i + 1) == singular) return 2;
  if (todos && t.n(i + 2) == plural) return 3;
  if (t.n(i) == adverbio) return 1;
  return 0;
}

/// Os dias da semana seguidos a partir de [j] ("segunda, quarta e sexta",
/// "segunda a sexta"): os dias, onde acabou, se veio no plural e se foi um
/// intervalo.
(Set<int>, int, bool, bool) _diasEmSequencia(_Texto t, int j) {
  final dias = <int>{};
  var plural = false;
  var intervalo = false;
  var fim = j;
  while (true) {
    final palavra = t.n(fim);
    final dia = _diaDaSemana(palavra);
    if (dia == null) break;
    dias.add(dia);
    plural = plural || _diasNoPlural.containsKey(palavra);
    fim++;
    if (t.n(fim) == 'feira' || t.n(fim) == 'feiras') fim++;
    final ate = t.n(fim) == 'a' ? _diaDaSemana(t.n(fim + 1)) : null;
    if (ate != null) {
      for (var d = dia; d != ate; d = d % 7 + 1) {
        dias.add(d);
      }
      intervalo = true;
      fim++;
      continue;
    }
    if (t.n(fim) == 'e' && _diaDaSemana(t.n(fim + 1)) != null) {
      fim++;
    } else if (_diaDaSemana(t.n(fim)) == null) {
      break;
    }
  }
  return (dias, fim, plural, intervalo);
}

int? _diaDaSemana(String? palavra) =>
    _diasDaSemana[palavra] ?? _diasNoPlural[palavra];

/// A primeira vez de uma repetição sem data: hoje, se cair hoje; senão a
/// próxima.
DateTime _primeiraVez(Repeticao repeticao, DateTime hoje) {
  if (repeticao case TodoMes(:final dia)) {
    final ultimo = DateTime(hoje.year, hoje.month + 1, 0).day;
    final esteMes = DateTime(
      hoje.year,
      hoje.month,
      dia > ultimo ? ultimo : dia,
    );
    return esteMes.isBefore(hoje) ? proximaDepois(repeticao, esteMes) : esteMes;
  }
  return proximaDepois(repeticao, _maisDias(hoje, -1));
}

// ---------------------------------------------------------------------------
// Data e hora (#21)

typedef _Quando = ({DateTime? data, HoraDoDia? hora, List<String> duvidas});

_Quando _lerQuando(_Texto t, DateTime agora, {required bool comRepeticao}) {
  final hoje = _dia(agora);
  final datas = <DateTime>[];
  final horas = <(HoraDoDia, bool)>[]; // (a hora, se veio com o período)
  final duvidas = <String>[];
  int? indiceDoDiaDaSemana;
  var semanaQueVem = false;

  _lerDaquiA(t, agora, datas, horas);

  for (var i = 0; i < t.tamanho; i++) {
    final palavra = t.n(i);
    if (palavra == null) continue;
    if (t.sequencia(i, const ['depois', 'de', 'amanha'])) {
      t.usar(i, i + 3);
      datas.add(_maisDias(hoje, 2));
    } else if (palavra == 'amanha') {
      t.usar(i, i + 1);
      datas.add(_maisDias(hoje, 1));
    } else if (palavra == 'hoje' || palavra == 'hj') {
      t.usar(i, i + 1);
      datas.add(hoje);
    } else if (_semanaQueVem(t, i)) {
      semanaQueVem = true;
    } else if (t.sequencia(i, const ['fim', 'de', 'semana'])) {
      // "no fim de semana": o sábado (ou hoje, se já é fim de semana)
      t.usar(_antesDe(t, i, _antesDoDiaDaSemana), i + 3);
      var data = hoje;
      while (data.weekday < DateTime.saturday) {
        data = _maisDias(data, 1);
      }
      datas.add(data);
    } else if (_dataPorDia(t, i, hoje, duvidas) case final data?) {
      datas.add(data);
    } else if (_dataComBarra(t, i, hoje, duvidas) case final data?) {
      datas.add(data);
    } else if (_diasDaSemana[palavra] case final dia?
        when t.n(i) != null && !_ordinal(t, i)) {
      // "sexta", "na sexta-feira", "próxima segunda", "quinta que vem": a
      // primeira depois de hoje
      var fim = i + 1;
      if (t.n(fim) == 'feira') fim++;
      if (t.sequencia(fim, const ['que', 'vem'])) fim += 2;
      t.usar(_antesDe(t, i, _antesDoDiaDaSemana), fim);
      var data = _maisDias(hoje, 1);
      while (data.weekday != dia) {
        data = _maisDias(data, 1);
      }
      indiceDoDiaDaSemana = datas.length;
      datas.add(data);
    }
  }
  if (semanaQueVem) {
    // A semana começa na segunda, como a grade da Agenda.
    final domingo = _maisDias(hoje, DateTime.sunday - hoje.weekday);
    if (indiceDoDiaDaSemana case final k?) {
      if (!datas[k].isAfter(domingo)) datas[k] = _maisDias(datas[k], 7);
    } else {
      datas.add(_maisDias(hoje, 7));
    }
  }

  for (var i = 0; i < t.tamanho; i++) {
    if (_horaEm(t, i) case final achada?) horas.add(achada);
  }

  if (datas.toSet().length > 1) duvidas.add('Tem mais de uma data.');
  if (horas.map((h) => h.$1).toSet().length > 1) {
    duvidas.add('Tem mais de uma hora.');
  }
  var data = datas.firstOrNull;
  var hora = horas.firstOrNull?.$1;
  final comPeriodo = horas.firstOrNull?.$2 ?? false;

  // "às 2" é de tarde: ninguém marca às duas da manhã sem dizer.
  if (hora != null && !comPeriodo && hora.horas >= 1 && hora.horas <= 4) {
    hora = (horas: hora.horas + 12, minutos: hora.minutos);
  }
  if (hora != null && !comRepeticao && (data == null || data == hoje)) {
    if (_instante(hoje, hora).isAfter(agora)) {
      data ??= hoje;
    } else {
      // "às 7", já depois das 7 da manhã: as 7 da noite, se ainda dá tempo;
      // senão, amanhã.
      final daNoite = (horas: hora.horas + 12, minutos: hora.minutos);
      if (!comPeriodo &&
          hora.horas >= 1 &&
          hora.horas <= 11 &&
          _instante(hoje, daNoite).isAfter(agora)) {
        hora = daNoite;
        data = hoje;
      } else {
        data ??= _maisDias(hoje, 1);
      }
    }
  }
  if (data != null && data.isBefore(hoje)) {
    duvidas.add('A data já passou.');
  } else if (data != null &&
      hora != null &&
      !comRepeticao &&
      !_instante(data, hora).isAfter(agora)) {
    duvidas.add('A hora já passou.');
  }
  return (data: data, hora: hora, duvidas: duvidas);
}

/// "a segunda parcela", "a quarta aula": o número, não o dia da semana.
bool _ordinal(_Texto t, int i) =>
    t.n(i - 1) == 'a' &&
    t.n(i + 1) != 'feira' &&
    !t.sequencia(i + 1, const ['que', 'vem']);

/// Onde começa o trecho em [i], contando as palavras de [antes] logo antes
/// ("na próxima sexta").
int _antesDe(_Texto t, int i, Set<String> antes) {
  var de = i;
  while (antes.contains(t.n(de - 1))) {
    de--;
  }
  return de;
}

bool _semanaQueVem(_Texto t, int i) {
  for (final jeito in const [
    ['semana', 'que', 'vem'],
    ['proxima', 'semana'],
  ]) {
    if (t.sequencia(i, jeito)) {
      final de = _antesDe(t, i, const {'na', 'da', 'pra', 'para'});
      t.usar(de, i + jeito.length);
      return true;
    }
  }
  return false;
}

/// "daqui a 20 minutos", "em 2 horas", "dentro de 3 dias", "daqui a meia
/// hora", "daqui a uma hora e meia".
void _lerDaquiA(
  _Texto t,
  DateTime agora,
  List<DateTime> datas,
  List<(HoraDoDia, bool)> horas,
) {
  for (var i = 0; i < t.tamanho; i++) {
    final int j;
    if (t.n(i) == 'daqui') {
      j = t.n(i + 1) == 'a' ? i + 2 : i + 1;
    } else if (t.n(i) == 'em') {
      j = i + 1;
    } else if (t.sequencia(i, const ['dentro', 'de'])) {
      j = i + 2;
    } else {
      continue;
    }
    Duration? duracao;
    var fim = j;
    if (t.sequencia(j, const ['meia', 'hora'])) {
      duracao = const Duration(minutes: 30);
      fim = j + 2;
    } else if (_numero(t, j) case (final quantos, final tamanho)) {
      final unidade = t.n(j + tamanho);
      fim = j + tamanho + 1;
      final meses = switch (unidade) {
        'mes' || 'meses' => quantos,
        'ano' || 'anos' => 12 * quantos,
        _ => null,
      };
      if (meses != null) {
        t.usar(i, fim);
        datas.add(_maisMeses(_dia(agora), meses));
        continue;
      }
      duracao = switch (unidade) {
        'minuto' || 'minutos' || 'min' => Duration(minutes: quantos),
        'hora' || 'horas' || 'h' => Duration(hours: quantos),
        'dia' || 'dias' => Duration(days: quantos),
        'semana' || 'semanas' => Duration(days: 7 * quantos),
        _ => null,
      };
      if (_unidadesDeHora.contains(unidade) &&
          t.sequencia(fim, const ['e', 'meia'])) {
        duracao = Duration(hours: quantos, minutes: 30);
        fim += 2;
      }
    }
    if (duracao == null) continue;
    t.usar(i, fim);
    if (duracao.inDays > 0) {
      datas.add(_maisDias(_dia(agora), duracao.inDays));
    } else {
      final instante = agora.add(duracao);
      datas.add(_dia(instante));
      horas.add(((horas: instante.hour, minutos: instante.minute), true));
    }
  }
}

/// "dia 5", "no dia 5 de dezembro", "5 de dezembro de 2027". Dia sem mês que
/// já passou fica para o mês seguinte; dia com mês, para o ano seguinte.
DateTime? _dataPorDia(_Texto t, int i, DateTime hoje, List<String> duvidas) {
  final comDia = t.n(i) == 'dia';
  final j = comDia ? i + 1 : i;
  final numero = _numero(t, j);
  if (numero == null) return null;
  final (dia, tamanho) = numero;
  if (dia < 1 || dia > 31) return null;
  final de = comDia ? _antesDe(t, i, _antesDoDia) : i;
  var fim = j + tamanho;
  final mes = t.n(fim) == 'de' ? _meses[t.n(fim + 1)] : null;
  if (mes == null) {
    if (!comDia) return null;
    t.usar(de, fim);
    for (var k = 0; ; k++) {
      final data = DateTime(hoje.year, hoje.month + k, dia);
      if (data.day == dia && !data.isBefore(hoje)) return data;
    }
  }
  fim += 2;
  int? ano;
  if (t.n(fim) == 'de') {
    final a = int.tryParse(t.n(fim + 1) ?? '');
    if (a != null && a >= 2000 && a < 2200) {
      ano = a;
      fim += 2;
    }
  }
  t.usar(de, fim);
  return _dataQueExiste(ano, mes, dia, hoje, duvidas);
}

/// "5/12", "05/12/27", "05/12/2027".
DateTime? _dataComBarra(_Texto t, int i, DateTime hoje, List<String> duvidas) {
  final palavra = t.n(i);
  if (palavra == null) return null;
  final m = RegExp(r'^(\d{1,2})/(\d{1,2})(?:/(\d{2}|\d{4}))?$')
      .firstMatch(palavra);
  if (m == null) return null;
  final dia = int.parse(m[1]!);
  final mes = int.parse(m[2]!);
  if (mes < 1 || mes > 12 || dia < 1 || dia > 31) return null;
  final ano = m[3] == null ? null : int.parse(m[3]!);
  t.usar(_antesDe(t, i, {'dia', ..._antesDoDia}), i + 1);
  return _dataQueExiste(
    ano == null || ano >= 100 ? ano : 2000 + ano,
    mes,
    dia,
    hoje,
    duvidas,
  );
}

/// O dia [dia] do [mes]: no [ano], ou na próxima vez a partir de hoje. Uma
/// data que não existe ("30 de fevereiro") vira dúvida.
DateTime? _dataQueExiste(
  int? ano,
  int mes,
  int dia,
  DateTime hoje,
  List<String> duvidas,
) {
  for (var a = ano ?? hoje.year; a <= (ano ?? hoje.year + 4); a++) {
    final data = DateTime(a, mes, dia);
    if (data.day != dia) continue;
    if (ano != null || !data.isBefore(hoje)) return data;
  }
  duvidas.add('A data não existe.');
  return null;
}

/// A hora que começa em [i], e se veio com o período ("da tarde").
(HoraDoDia, bool)? _horaEm(_Texto t, int i) {
  final palavra = t.n(i);
  if (palavra == null) return null;

  // meio-dia e meia-noite (e "meio-dia e meia")
  final meioDia = palavra == 'meiodia'
      ? 1
      : t.sequencia(i, const ['meio', 'dia'])
      ? 2
      : 0;
  final meiaNoite = palavra == 'meianoite'
      ? 1
      : t.sequencia(i, const ['meia', 'noite'])
      ? 2
      : 0;
  if (meioDia > 0 || meiaNoite > 0) {
    var fim = i + meioDia + meiaNoite;
    var minutos = 0;
    if (t.sequencia(fim, const ['e', 'meia'])) {
      minutos = 30;
      fim += 2;
    }
    t.usar(_antesDe(t, i, _antesDoMeioDia), fim);
    return ((horas: meioDia > 0 ? 12 : 0, minutos: minutos), true);
  }

  // "às 9", "às nove e meia", "9h30", "9 horas", "às 7 da noite", "à uma"
  final marca = _antesDaHora.contains(palavra) ? palavra : null;
  final j = marca == null ? i : i + 1;
  int horas;
  var minutos = 0;
  int fim;
  if (_horaCompacta(t.n(j)) case final compacta?) {
    horas = compacta.horas;
    minutos = compacta.minutos;
    fim = j + 1;
  } else if (_numero(t, j) case (final n, final tamanho)) {
    fim = j + tamanho;
    final seguinte = t.n(fim);
    final comUnidade = _unidadesDeHora.contains(seguinte);
    final comPeriodo =
        _antesDoPeriodo.contains(seguinte) && _periodos.contains(t.n(fim + 1));
    final eMeia = seguinte == 'e' && t.n(fim + 1) == 'meia';
    final aceita = switch (marca) {
      // "comprar 2 pães" não é hora; "9 horas", "9 e meia", "7 da noite" é.
      null => comUnidade || comPeriodo || eMeia,
      // "à uma" é hora; "ir a uma reunião" não.
      'a' =>
        n == 1 &&
            (seguinte == null || seguinte == 'e' || comUnidade || comPeriodo),
      // "às 3 buscar a Ana" é hora; "pagar as 2 contas" não.
      _ => !_pareceCoisa(seguinte),
    };
    if (!aceita) return _periodoEm(t, i);
    horas = n;
    if (comUnidade) fim++;
  } else {
    return _periodoEm(t, i);
  }
  // "e meia", "e quinze", "e 15 minutos"
  if (minutos == 0 && t.n(fim) == 'e') {
    if (t.n(fim + 1) == 'meia') {
      minutos = 30;
      fim += 2;
    } else if (_numero(t, fim + 1) case (final m, final tamanho)
        when m > 0 && m < 60) {
      minutos = m;
      fim += 1 + tamanho;
      if (_unidadesDeMinuto.contains(t.n(fim))) fim++;
    }
  }
  if (horas > 23 || minutos > 59) return null;
  var comPeriodo = false;
  if (_antesDoPeriodo.contains(t.n(fim)) && _periodos.contains(t.n(fim + 1))) {
    final periodo = t.n(fim + 1);
    if ((periodo == 'tarde' || periodo == 'noite') && horas < 12) horas += 12;
    if (periodo == 'noite' && horas == 12) horas = 0;
    comPeriodo = true;
    fim += 2;
  }
  t.usar(i, fim);
  return ((horas: horas, minutos: minutos), comPeriodo);
}

/// Uma palavra no plural logo depois do número: são coisas, não a hora.
bool _pareceCoisa(String? palavra) =>
    palavra != null &&
    palavra.length > 3 &&
    palavra.endsWith('s') &&
    !_unidadesDeHora.contains(palavra) &&
    !_pluraisQueNaoSaoCoisas.contains(palavra);

/// Período sem hora: "de manhã", "à tarde", "à noite", "cedo", "no almoço".
(HoraDoDia, bool)? _periodoEm(_Texto t, int i) {
  for (final (jeito, hora) in _jeitosDePeriodo) {
    final palavras = jeito.split(' ');
    if (t.sequencia(i, palavras)) {
      t.usar(i, i + palavras.length);
      return (hora, true);
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// As tabelas (palavras já normalizadas: minúsculas e sem acento)

/// O que a pessoa diz antes do lembrete; sai do começo do título.
const _gatilhos = [
  'me lembra', 'me lembre', 'me lembrar', 'me relembra', 'lembrar', 'lembra', //
  'lembre', 'lembrete', 'novo lembrete', 'criar lembrete', 'cria um lembrete',
  'criar um lembrete', 'crie um lembrete', 'nao me deixa esquecer',
  'nao posso esquecer', 'nao esquecer', 'nao esquece', 'nao esqueca',
  'eu preciso', 'preciso', 'eu tenho', 'tenho', 'anota', 'anotar', 'anote',
  'me avisa', 'me avise', 'me avisar', 'avisar',
];

const _ligacoesNoComeco = {
  'de', 'do', 'da', 'dos', 'das', 'que', 'pra', 'para', 'e', 'a', 'o', 'as', //
  'os',
};

const _ligacoesNoFim = {
  'de', 'do', 'da', 'dos', 'das', 'na', 'no', 'nas', 'nos', 'as', 'a', 'o', //
  'os', 'ao', 'aos', 'e', 'ou', 'para', 'pra', 'pro', 'em', 'dia', 'pelas',
  'pela', 'pelo', 'que', 'proxima', 'proximo', 'essa', 'esse', 'esta', 'este',
  'nessa', 'nesse', 'nesta', 'neste', 'ate', 'com', 'por', 'mais', 'bem', 'la',
};

const _antesDaHora = {'as', 'a', 'pelas'};

const _antesDoMeioDia = {'ao', 'a', 'as', 'pelo', 'pela'};

const _antesDoPeriodo = {'da', 'de', 'a', 'pela'};

const _antesDoDia = {'no', 'ate', 'pro', 'para', 'pra'};

const _periodos = {'manha', 'tarde', 'noite', 'madrugada'};

const _unidadesDeHora = {'h', 'hs', 'hrs', 'hora', 'horas'};

const _unidadesDeMinuto = {'min', 'minuto', 'minutos'};

const _antesDoDiaDaSemana = {
  'na', 'no', 'nessa', 'nesse', 'nesta', 'neste', 'essa', 'esse', 'esta', //
  'este', 'proxima', 'proximo', 'ate',
};

const _antesDoPlural = {'as', 'nas', 'aos', 'nos', 'em', 'de'};

const _unidades = {
  'um': 1, 'uma': 1, 'primeiro': 1, 'dois': 2, 'duas': 2, 'tres': 3, //
  'quatro': 4, 'cinco': 5, 'seis': 6, 'sete': 7, 'oito': 8, 'nove': 9,
  'dez': 10, 'onze': 11, 'doze': 12, 'treze': 13, 'catorze': 14,
  'quatorze': 14, 'quinze': 15, 'dezesseis': 16, 'dezessete': 17,
  'dezoito': 18, 'dezenove': 19,
};

const _dezenas = {'vinte': 20, 'trinta': 30, 'quarenta': 40, 'cinquenta': 50};

const _meses = {
  'janeiro': 1, 'jan': 1, 'fevereiro': 2, 'fev': 2, 'marco': 3, 'mar': 3, //
  'abril': 4, 'abr': 4, 'maio': 5, 'mai': 5, 'junho': 6, 'jun': 6, 'julho': 7,
  'jul': 7, 'agosto': 8, 'ago': 8, 'setembro': 9, 'set': 9, 'outubro': 10,
  'out': 10, 'novembro': 11, 'nov': 11, 'dezembro': 12, 'dez': 12,
};

/// 1 é segunda e 7 é domingo, como o `DateTime.weekday`.
const _diasDaSemana = {
  'segunda': 1,
  'terca': 2,
  'quarta': 3,
  'quinta': 4,
  'sexta': 5,
  'sabado': 6, //
  'domingo': 7,
};

const _diasNoPlural = {
  'segundas': 1, 'tercas': 2, 'quartas': 3, 'quintas': 4, 'sextas': 5, //
  'sabados': 6, 'domingos': 7,
};

const _jeitosDeTodoDia = [
  ('todo santo dia', null),
  ('todos os dias', null),
  ('todo dia', null),
  ('toda dia', null),
  ('diariamente', null),
  ('toda manha', horaDaManha),
  ('todas as manhas', horaDaManha),
  ('toda tarde', horaDaTarde),
  ('todas as tardes', horaDaTarde),
  ('toda noite', horaDaNoite),
  ('todas as noites', horaDaNoite),
];

/// Repetições que o app não faz: a frase vira dúvida, e a folha abre.
const _repeticoesQueOAppNaoFaz = [
  ['cada'],
  ['hora', 'em', 'hora'],
  ['dia', 'sim', 'dia', 'nao'],
];

const _pluraisQueNaoSaoCoisas = {'mais', 'menos', 'depois', 'antes'};

/// (o jeito, os dias, se só vale com "todo" antes: "no fim de semana" é uma
/// data; "todo fim de semana", uma repetição).
const _jeitosDeSemana = [
  ('dias uteis', {1, 2, 3, 4, 5}, false),
  ('dia util', {1, 2, 3, 4, 5}, false),
  ('fins de semana', {6, 7}, false),
  ('fim de semana', {6, 7}, true),
];

const _jeitosDePeriodo = [
  ('no fim da tarde', horaDoFimDaTarde),
  ('fim da tarde', horaDoFimDaTarde),
  ('no final da tarde', horaDoFimDaTarde),
  ('final da tarde', horaDoFimDaTarde),
  ('no fim do dia', horaDoFimDaTarde),
  ('fim do dia', horaDoFimDaTarde),
  ('na hora do almoco', horaDoAlmoco),
  ('no almoco', horaDoAlmoco),
  ('bem cedo', horaDeCedo),
  ('cedinho', horaDeCedo),
  ('cedo', horaDeCedo),
  ('de manha', horaDaManha),
  ('pela manha', horaDaManha),
  ('a tarde', horaDaTarde),
  ('de tarde', horaDaTarde),
  ('pela tarde', horaDaTarde),
  ('a noite', horaDaNoite),
  ('de noite', horaDaNoite),
  ('pela noite', horaDaNoite),
];
