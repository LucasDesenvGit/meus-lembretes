import '../lembretes/hoje.dart';
import '../lembretes/lembrete.dart';

/// As regras do calendário da Agenda (#10), em funções puras: recebem o
/// [agora] e não conhecem tela nem banco.

/// O que o quadro mostra: os dias do mês, os meses do ano ou uma página de
/// 12 anos. O título sobe de nível (dias → meses → anos), como no
/// financas-local (Nielsen 4).
enum NivelDoCalendario { dias, meses, anos }

/// A marca de um lembrete embaixo do dia, na grade.
enum Marca { atrasado, pendente, feito }

/// O primeiro dia do mês de [dia].
DateTime inicioDoMes(DateTime dia) => DateTime(dia.year, dia.month);

/// Os dias da grade do mês: semanas inteiras, de domingo a sábado, do
/// domingo antes do dia 1 até o sábado depois do último dia.
List<DateTime> diasDaGrade(DateTime mes) {
  final primeiro = inicioDoMes(mes);
  final ultimo = DateTime(mes.year, mes.month + 1, 0);
  // DateTime.weekday: segunda é 1 e domingo é 7; a semana aqui começa no domingo.
  final antes = primeiro.weekday % 7;
  final depois = 6 - ultimo.weekday % 7;
  final total = antes + ultimo.day + depois;
  return [
    for (var i = 0; i < total; i++)
      DateTime(primeiro.year, primeiro.month, 1 - antes + i),
  ];
}

/// "novembro de 2026".
String textoDoMes(DateTime mes) =>
    '${nomesDosMeses[mes.month - 1]} de ${mes.year}';

/// O primeiro ano da página de 12 anos que contém [ano] (páginas a partir
/// de 1900, como no financas-local).
int inicioDaPaginaDeAnos(int ano) => ano - (ano - 1900) % 12;

/// Até três marcas para os lembretes de um dia: atrasado, pendente ou feito.
List<Marca> marcasDoDia(List<Lembrete> doDia, DateTime agora) => [
  for (final lembrete in doDia.take(3))
    if (lembrete.concluido)
      Marca.feito
    else if (estaAtrasado(lembrete, agora))
      Marca.atrasado
    else
      Marca.pendente,
];

/// "4 lembretes · 1 feito", "1 lembrete" ou "Nada neste dia".
String resumoDoDiaNaAgenda(List<Lembrete> doDia) {
  if (doDia.isEmpty) return 'Nada neste dia';
  final total = doDia.length == 1 ? '1 lembrete' : '${doDia.length} lembretes';
  final feitos = doDia.where((l) => l.concluido).length;
  return switch (feitos) {
    0 => total,
    1 => '$total · 1 feito',
    _ => '$total · $feitos feitos',
  };
}

/// O que o leitor de tela diz de um dia da grade: "28 de novembro, hoje,
/// 4 lembretes, 1 atrasado" (WCAG 1.1.1).
String rotuloDoDiaNaGrade(DateTime dia, List<Lembrete> doDia, DateTime agora) {
  final partes = ['${dia.day} de ${nomesDosMeses[dia.month - 1]}'];
  if (diasEntre(agora, dia) == 0) partes.add('hoje');
  if (doDia.isNotEmpty) {
    partes.add(doDia.length == 1 ? '1 lembrete' : '${doDia.length} lembretes');
    final atrasados = doDia
        .where((l) => !l.concluido && estaAtrasado(l, agora))
        .length;
    if (atrasados > 0) {
      partes.add(atrasados == 1 ? '1 atrasado' : '$atrasados atrasados');
    }
  }
  return partes.join(', ');
}

/// Os lembretes de cada dia, a partir da lista do período (que já vem em
/// ordem do repositório).
Map<DateTime, List<Lembrete>> porDia(List<Lembrete> doPeriodo) {
  final dias = <DateTime, List<Lembrete>>{};
  for (final lembrete in doPeriodo) {
    final data = lembrete.data;
    if (data == null) continue;
    dias
        .putIfAbsent(DateTime(data.year, data.month, data.day), () => [])
        .add(lembrete);
  }
  return dias;
}
