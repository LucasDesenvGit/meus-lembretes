import 'lembrete.dart';

/// As regras da tela Hoje (#7), em funções puras: recebem o [agora] e não
/// conhecem tela nem banco.

/// Os grupos da tela Hoje, nesta ordem (aprovados no protótipo da #3).
enum GrupoDeHoje {
  atrasados('Atrasados'),
  hoje('Hoje'),
  proximos('Próximos 7 dias'),
  semData('Sem data');

  const GrupoDeHoje(this.titulo);
  final String titulo;
}

typedef Grupo = ({GrupoDeHoje grupo, List<Lembrete> lembretes});

/// Separa os [pendentes] nos grupos, mantendo a ordem em que vieram, e só
/// devolve os grupos com algum lembrete. Atrasado é o de um dia que já
/// passou; o de hoje com hora passada fica em Hoje, com a hora em vermelho,
/// para não pular de grupo ao longo do dia. O que é para depois de 7 dias
/// não entra: aparece na Agenda (#10).
List<Grupo> agruparParaHoje(List<Lembrete> pendentes, DateTime agora) {
  final porGrupo = {for (final g in GrupoDeHoje.values) g: <Lembrete>[]};
  for (final lembrete in pendentes) {
    final data = lembrete.data;
    if (data == null) {
      porGrupo[GrupoDeHoje.semData]!.add(lembrete);
      continue;
    }
    final dias = diasEntre(agora, data);
    if (dias < 0) {
      porGrupo[GrupoDeHoje.atrasados]!.add(lembrete);
    } else if (dias == 0) {
      porGrupo[GrupoDeHoje.hoje]!.add(lembrete);
    } else if (dias <= 7) {
      porGrupo[GrupoDeHoje.proximos]!.add(lembrete);
    }
  }
  return [
    for (final MapEntry(key: grupo, value: lembretes) in porGrupo.entries)
      if (lembretes.isNotEmpty) (grupo: grupo, lembretes: lembretes),
  ];
}

/// Se o lembrete está atrasado: de um dia que já passou, ou de hoje com a
/// hora já passada (esse continua no grupo Hoje, só com a hora em vermelho).
bool estaAtrasado(Lembrete lembrete, DateTime agora) {
  final data = lembrete.data;
  if (data == null) return false;
  final dias = diasEntre(agora, data);
  if (dias != 0) return dias < 0;
  final hora = lembrete.hora;
  return hora != null &&
      hora.horas * 60 + hora.minutos < agora.hour * 60 + agora.minute;
}

/// O resumo do cartão do topo: quantos faltam hoje, quantos de hoje já foram
/// feitos e quantos estão atrasados.
typedef ResumoDoDia = ({int paraHoje, int feitosHoje, int atrasados});

ResumoDoDia resumoDoDia(
  List<Lembrete> pendentes,
  List<Lembrete> concluidos,
  DateTime agora,
) {
  bool deHoje(Lembrete l) => l.data != null && diasEntre(agora, l.data!) == 0;
  return (
    paraHoje: pendentes.where(deHoje).length,
    feitosHoje: concluidos.where(deHoje).length,
    atrasados: pendentes
        .where((l) => l.data != null && diasEntre(agora, l.data!) < 0)
        .length,
  );
}

/// "Bom dia!" das 5h ao meio-dia, "Boa tarde!" até as 18h, "Boa noite!" depois.
String saudacao(DateTime agora) => switch (agora.hour) {
  >= 5 && < 12 => 'Bom dia!',
  >= 12 && < 18 => 'Boa tarde!',
  _ => 'Boa noite!',
};

/// A frase principal do cartão de resumo e a de baixo (ou `null`).
(String, String?) textosDoResumo(ResumoDoDia resumo) {
  final principal = switch (resumo) {
    (paraHoje: 0, feitosHoje: > 0, atrasados: _) => 'Tudo feito por hoje',
    (paraHoje: 0, feitosHoje: _, atrasados: _) => 'Nada para hoje',
    (paraHoje: 1, feitosHoje: _, atrasados: _) => '1 lembrete para hoje',
    (paraHoje: final n, feitosHoje: _, atrasados: _) =>
      '$n lembretes para hoje',
  };
  final detalhe = switch (resumo.atrasados) {
    0 => null,
    1 => 'e 1 atrasado',
    final n => 'e $n atrasados',
  };
  return (principal, detalhe);
}

/// Quando é o lembrete, como se fala (Nielsen 2): "10:30" e "dia todo" em
/// Hoje; "ontem, 18:00", "amanhã", "seg., 30 de nov." nos outros dias.
/// `null` para o sem data.
String? textoQuando(Lembrete lembrete, DateTime agora) {
  final data = lembrete.data;
  if (data == null) return null;
  final hora = lembrete.hora == null ? null : horaParaTexto(lembrete.hora!);
  if (diasEntre(agora, data) == 0) return hora ?? 'dia todo';
  final dia = rotuloDoDia(data, agora);
  return hora == null ? dia : '$dia, $hora';
}

/// Para quando o lembrete está marcado, para a frase da folha de criar e a
/// barra de aviso (Nielsen 1): "hoje às 10:30", "amanhã, o dia todo",
/// "seg., 30 de nov. às 09:00" ou "sem data".
String textoDoAgendamento(DateTime? data, HoraDoDia? hora, DateTime agora) {
  if (data == null) return 'sem data';
  final dia = rotuloDoDia(data, agora);
  return hora == null ? '$dia, o dia todo' : '$dia às ${horaParaTexto(hora)}';
}

/// Quando foi feito: "feito hoje, 08:00", "feito sáb., 28 de nov., 18:00".
String textoFeito(DateTime concluidoEm, DateTime agora) {
  final hora = horaParaTexto((
    horas: concluidoEm.hour,
    minutos: concluidoEm.minute,
  ));
  return 'feito ${rotuloDoDia(concluidoEm, agora)}, $hora';
}

/// O grupo Feitos hoje (#38): os [concluidos] hoje, na ordem em que vieram
/// (do mais recente ao mais antigo). Ficam riscados no fim da tela Hoje, e o
/// visto desmarca ali mesmo (Nielsen 3); no outro dia, o grupo some.
List<Lembrete> feitosHoje(List<Lembrete> concluidos, DateTime agora) => [
  for (final lembrete in concluidos)
    if (lembrete.concluidoEm != null &&
        diasEntre(agora, lembrete.concluidoEm!) == 0)
      lembrete,
];

/// Na linha do grupo Feitos hoje: "feito às 08:05" (o dia já está no grupo).
String textoFeitoAs(DateTime concluidoEm) =>
    'feito às ${horaParaTexto((horas: concluidoEm.hour, minutos: concluidoEm.minute))}';

/// "hoje", "ontem", "amanhã" ou "seg., 30 de nov." (com o ano, se não for o
/// deste ano).
String rotuloDoDia(DateTime dia, DateTime agora) {
  switch (diasEntre(agora, dia)) {
    case 0:
      return 'hoje';
    case -1:
      return 'ontem';
    case 1:
      return 'amanhã';
  }
  final ano = dia.year == agora.year ? '' : ' de ${dia.year}';
  return '${semanaCurta[dia.weekday - 1]}, ${dia.day} de '
      '${mesesCurtos[dia.month - 1]}$ano';
}

/// "sábado, 28 de novembro", o dia em cima do título da tela.
String textoDoDia(DateTime dia) =>
    '${nomesDaSemana[dia.weekday - 1]}, ${dia.day} de ${nomesDosMeses[dia.month - 1]}';

/// Quantos dias do calendário vão de [de] até [ate] (negativo se [ate] já
/// passou), sem errar na troca de horário de verão.
int diasEntre(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

const nomesDaSemana = [
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
];
const semanaCurta = ['seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.', 'dom.'];
const nomesDosMeses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];
const mesesCurtos = [
  'jan.',
  'fev.',
  'mar.',
  'abr.',
  'maio',
  'jun.',
  'jul.',
  'ago.',
  'set.',
  'out.',
  'nov.',
  'dez.',
];
