import 'package:flutter_test/flutter_test.dart';
import 'package:meus_lembretes/lembretes/lembrete.dart';
import 'package:meus_lembretes/lembretes/leitor_de_frase.dart';
import 'package:meus_lembretes/lembretes/repeticao.dart';

/// Sábado, 28/11/2026, 9h.
final agora = DateTime(2026, 11, 28, 9);

DateTime d(int dia, int mes, [int ano = 2026]) => DateTime(ano, mes, dia);

HoraDoDia h(int horas, [int minutos = 0]) => (horas: horas, minutos: minutos);

typedef Caso = (
  String frase,
  String titulo, {
  DateTime? data,
  HoraDoDia? hora,
  Repeticao? repeticao,
});

/// O corpus (#20): frases do jeito que se fala, e o lembrete que cada uma dá.
/// Palavra nova no leitor entra aqui com a frase que a usa.
final corpus = <String, List<Caso>>{
  'gatilhos e título': [
    (
      'me lembra de pagar a conta de luz sexta às nove',
      'Pagar a conta de luz',
      data: d(4, 12),
      hora: h(9),
      repeticao: null,
    ),
    ('comprar pão', 'Comprar pão', data: null, hora: null, repeticao: null),
    (
      'Me lembra de comprar pão amanhã',
      'Comprar pão',
      data: d(29, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'lembrar de ligar pro João amanhã de manhã',
      'Ligar pro João',
      data: d(29, 11),
      hora: h(9),
      repeticao: null,
    ),
    (
      'não esquecer de levar o guarda-chuva',
      'Levar o guarda-chuva',
      data: null,
      hora: null,
      repeticao: null,
    ),
    (
      'preciso renovar a CNH dia 15',
      'Renovar a CNH',
      data: d(15, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'tenho que entregar o relatório na segunda',
      'Entregar o relatório',
      data: d(30, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'amanhã me lembra de levar o lixo pra fora',
      'Levar o lixo pra fora',
      data: d(29, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'me avisa pra tomar água daqui a 20 minutos',
      'Tomar água',
      data: d(28, 11),
      hora: h(9, 20),
      repeticao: null,
    ),
    (
      'anota dentista dia 3 de dezembro às 14h',
      'Dentista',
      data: d(3, 12),
      hora: h(14),
      repeticao: null,
    ),
    (
      'Comprar leite, ovos e pão amanhã.',
      'Comprar leite, ovos e pão',
      data: d(29, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'me lembra por favor de ligar pra Ana',
      'Ligar pra Ana',
      data: null,
      hora: null,
      repeticao: null,
    ),
    (
      'AMANHÃ ÀS 10 DENTISTA',
      'DENTISTA',
      data: d(29, 11),
      hora: h(10),
      repeticao: null,
    ),
    (
      'Lembrete: comprar ração dia 2',
      'Comprar ração',
      data: d(2, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'consulta às 8h amanhã no posto',
      'Consulta no posto',
      data: d(29, 11),
      hora: h(8),
      repeticao: null,
    ),
    (
      'pagar a segunda parcela do carro',
      'Pagar a segunda parcela do carro',
      data: null,
      hora: null,
      repeticao: null,
    ),
    (
      'me lembra de pagar as 2 contas amanhã',
      'Pagar as 2 contas',
      data: d(29, 11),
      hora: null,
      repeticao: null,
    ),
  ],
  'datas': [
    (
      'reunião hoje às 15h',
      'Reunião',
      data: d(28, 11),
      hora: h(15),
      repeticao: null,
    ),
    (
      'consulta depois de amanhã às 10',
      'Consulta',
      data: d(30, 11),
      hora: h(10),
      repeticao: null,
    ),
    (
      'chamar o encanador sexta-feira',
      'Chamar o encanador',
      data: d(4, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'pagar o boleto na próxima segunda',
      'Pagar o boleto',
      data: d(30, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'jantar com a Bia quinta que vem às 20h',
      'Jantar com a Bia',
      data: d(3, 12),
      hora: h(20),
      repeticao: null,
    ),
    (
      'levar o carro na revisão sexta da semana que vem',
      'Levar o carro na revisão',
      data: d(4, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'domingo da semana que vem almoço na casa da vó',
      'Almoço na casa da vó',
      data: d(6, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'vacina do cachorro na semana que vem',
      'Vacina do cachorro',
      data: d(5, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'aniversário da Ana 12 de dezembro',
      'Aniversário da Ana',
      data: d(12, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'matrícula 5 de janeiro',
      'Matrícula',
      data: d(5, 1, 2027),
      hora: null,
      repeticao: null,
    ),
    ('prova dia 10/12', 'Prova', data: d(10, 12), hora: null, repeticao: null),
    (
      'viagem 20/01/2027',
      'Viagem',
      data: d(20, 1, 2027),
      hora: null,
      repeticao: null,
    ),
    (
      'pagar o IPVA daqui a 3 dias',
      'Pagar o IPVA',
      data: d(1, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'trocar a água do filtro em 2 semanas',
      'Trocar a água do filtro',
      data: d(12, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'olhar o forno em 15 minutos',
      'Olhar o forno',
      data: d(28, 11),
      hora: h(9, 15),
      repeticao: null,
    ),
    (
      'sair daqui a uma hora e meia',
      'Sair',
      data: d(28, 11),
      hora: h(10, 30),
      repeticao: null,
    ),
    (
      'pegar a encomenda no fim de semana',
      'Pegar a encomenda',
      data: d(28, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'dia 28 cortar o cabelo',
      'Cortar o cabelo',
      data: d(28, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'consulta dia vinte e cinco',
      'Consulta',
      data: d(25, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'pagar o condomínio dia primeiro',
      'Pagar o condomínio',
      data: d(1, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'pagar o boleto até sexta',
      'Pagar o boleto',
      data: d(4, 12),
      hora: null,
      repeticao: null,
    ),
    (
      'festa no dia 31 de dezembro às 22h',
      'Festa',
      data: d(31, 12),
      hora: h(22),
      repeticao: null,
    ),
    (
      'renovar o seguro 15 de março de 2027',
      'Renovar o seguro',
      data: d(15, 3, 2027),
      hora: null,
      repeticao: null,
    ),
    (
      'trocar a escova de dentes daqui a 3 meses',
      'Trocar a escova de dentes',
      data: d(28, 2, 2027),
      hora: null,
      repeticao: null,
    ),
    (
      'sábado que vem churrasco',
      'Churrasco',
      data: d(5, 12),
      hora: null,
      repeticao: null,
    ),
  ],
  'horas': [
    (
      'ligar para a Ana às 7',
      'Ligar para a Ana',
      data: d(28, 11),
      hora: h(19),
      repeticao: null,
    ),
    (
      'ligar para a Ana às 8 da manhã',
      'Ligar para a Ana',
      data: d(29, 11),
      hora: h(8),
      repeticao: null,
    ),
    (
      'acordar amanhã às 6',
      'Acordar',
      data: d(29, 11),
      hora: h(6),
      repeticao: null,
    ),
    (
      'remédio às nove e meia',
      'Remédio',
      data: d(28, 11),
      hora: h(9, 30),
      repeticao: null,
    ),
    (
      'buscar as crianças às 5 da tarde',
      'Buscar as crianças',
      data: d(28, 11),
      hora: h(17),
      repeticao: null,
    ),
    (
      'pizza às 8 da noite',
      'Pizza',
      data: d(28, 11),
      hora: h(20),
      repeticao: null,
    ),
    (
      'desligar o forno à meia-noite',
      'Desligar o forno',
      data: d(29, 11),
      hora: h(0),
      repeticao: null,
    ),
    (
      'almoço com o time ao meio-dia',
      'Almoço com o time',
      data: d(28, 11),
      hora: h(12),
      repeticao: null,
    ),
    (
      'estudar à tarde',
      'Estudar',
      data: d(28, 11),
      hora: h(15),
      repeticao: null,
    ),
    (
      'ligar pro banco amanhã cedo',
      'Ligar pro banco',
      data: d(29, 11),
      hora: h(7),
      repeticao: null,
    ),
    (
      'pagar a fatura hoje à noite',
      'Pagar a fatura',
      data: d(28, 11),
      hora: h(20),
      repeticao: null,
    ),
    (
      'regar as plantas de manhã',
      'Regar as plantas',
      data: d(29, 11),
      hora: h(9),
      repeticao: null,
    ),
    (
      'reunião às 14:30',
      'Reunião',
      data: d(28, 11),
      hora: h(14, 30),
      repeticao: null,
    ),
    (
      'dentista 16h30',
      'Dentista',
      data: d(28, 11),
      hora: h(16, 30),
      repeticao: null,
    ),
    (
      'aula às oito e quinze da noite',
      'Aula',
      data: d(28, 11),
      hora: h(20, 15),
      repeticao: null,
    ),
    (
      'remédio às 7 e 45',
      'Remédio',
      data: d(28, 11),
      hora: h(19, 45),
      repeticao: null,
    ),
    (
      'ir a uma reunião amanhã',
      'Ir a uma reunião',
      data: d(29, 11),
      hora: null,
      repeticao: null,
    ),
    (
      'almoço com o pai amanhã à uma',
      'Almoço com o pai',
      data: d(29, 11),
      hora: h(13),
      repeticao: null,
    ),
    (
      'buscar o pão às 3',
      'Buscar o pão',
      data: d(28, 11),
      hora: h(15),
      repeticao: null,
    ),
    (
      'ligar pra mãe às dezenove horas',
      'Ligar pra mãe',
      data: d(28, 11),
      hora: h(19),
      repeticao: null,
    ),
    (
      'mandar o e-mail no fim da tarde',
      'Mandar o e-mail',
      data: d(28, 11),
      hora: h(18),
      repeticao: null,
    ),
    (
      'pagar o boleto amanhã no almoço',
      'Pagar o boleto',
      data: d(29, 11),
      hora: h(12),
      repeticao: null,
    ),
    ('café às 10h', 'Café', data: d(28, 11), hora: h(10), repeticao: null),
    (
      'amanhã às 9 horas da manhã reunião',
      'Reunião',
      data: d(29, 11),
      hora: h(9),
      repeticao: null,
    ),
  ],
  'repetições': [
    (
      'tomar remédio todo dia às 8',
      'Tomar remédio',
      data: d(29, 11),
      hora: h(8),
      repeticao: const TodoDia(),
    ),
    (
      'tomar remédio todos os dias às 22h',
      'Tomar remédio',
      data: d(28, 11),
      hora: h(22),
      repeticao: const TodoDia(),
    ),
    (
      'academia toda segunda e quarta às 7 da manhã',
      'Academia',
      data: d(30, 11),
      hora: h(7),
      repeticao: TodaSemana({1, 3}),
    ),
    (
      'inglês às terças e quintas às 19h',
      'Inglês',
      data: d(1, 12),
      hora: h(19),
      repeticao: TodaSemana({2, 4}),
    ),
    (
      'pagar o aluguel todo dia 5',
      'Pagar o aluguel',
      data: d(5, 12),
      hora: null,
      repeticao: TodoMes(5),
    ),
    (
      'pagar a internet dia 10 de cada mês',
      'Pagar a internet',
      data: d(10, 12),
      hora: null,
      repeticao: TodoMes(10),
    ),
    (
      'conferir o extrato todo mês no dia 1',
      'Conferir o extrato',
      data: d(1, 12),
      hora: null,
      repeticao: TodoMes(1),
    ),
    (
      'pagar o IPTU todo mês',
      'Pagar o IPTU',
      data: d(28, 11),
      hora: null,
      repeticao: TodoMes(28),
    ),
    (
      'levar o lixo toda sexta à noite',
      'Levar o lixo',
      data: d(4, 12),
      hora: h(20),
      repeticao: TodaSemana({5}),
    ),
    (
      'faxina todo sábado',
      'Faxina',
      data: d(28, 11),
      hora: null,
      repeticao: TodaSemana({6}),
    ),
    (
      'feira todo domingo às 8',
      'Feira',
      data: d(29, 11),
      hora: h(8),
      repeticao: TodaSemana({7}),
    ),
    (
      'bater o ponto nos dias úteis às 8h',
      'Bater o ponto',
      data: d(30, 11),
      hora: h(8),
      repeticao: TodaSemana({1, 2, 3, 4, 5}),
    ),
    (
      'academia de segunda a sexta às 6h',
      'Academia',
      data: d(30, 11),
      hora: h(6),
      repeticao: TodaSemana({1, 2, 3, 4, 5}),
    ),
    (
      'arrumar a casa todo fim de semana',
      'Arrumar a casa',
      data: d(28, 11),
      hora: null,
      repeticao: TodaSemana({6, 7}),
    ),
    (
      'tirar o lixo reciclável às quartas',
      'Tirar o lixo reciclável',
      data: d(2, 12),
      hora: null,
      repeticao: TodaSemana({3}),
    ),
    (
      'revisar as metas toda semana',
      'Revisar as metas',
      data: d(28, 11),
      hora: null,
      repeticao: TodaSemana({6}),
    ),
    (
      'yoga toda semana na terça às 18h',
      'Yoga',
      data: d(1, 12),
      hora: h(18),
      repeticao: TodaSemana({2}),
    ),
    (
      'aniversário do Pedro todo dia 3 de março',
      'Aniversário do Pedro',
      data: d(3, 3, 2027),
      hora: null,
      repeticao: TodoAno(3, 3),
    ),
    (
      'aniversário de casamento todo ano dia 20 de dezembro',
      'Aniversário de casamento',
      data: d(20, 12),
      hora: null,
      repeticao: TodoAno(12, 20),
    ),
    (
      'tomar vitamina diariamente',
      'Tomar vitamina',
      data: d(28, 11),
      hora: null,
      repeticao: const TodoDia(),
    ),
    (
      'remédio todo dia de manhã',
      'Remédio',
      data: d(29, 11),
      hora: h(9),
      repeticao: const TodoDia(),
    ),
    (
      'me lembra de estudar todas as noites às 21h',
      'Estudar',
      data: d(28, 11),
      hora: h(21),
      repeticao: const TodoDia(),
    ),
    (
      'tomar remédio toda noite',
      'Tomar remédio',
      data: d(28, 11),
      hora: h(20),
      repeticao: const TodoDia(),
    ),
    (
      'buscar a Ana na escola às 17h toda segunda',
      'Buscar a Ana na escola',
      data: d(30, 11),
      hora: h(17),
      repeticao: TodaSemana({1}),
    ),
  ],
};

/// Frases que o leitor não deve criar sozinho: a folha abre para conferir.
const comDuvida = [
  'dentista sexta ou sábado',
  'reunião às 10 ou às 11',
  'amanhã às 9',
  'aniversário dia 30 de fevereiro',
  'correr hoje às 8 da manhã',
  'regar as plantas a cada 3 dias',
  'pilates segunda, quarta e sexta às 7h',
  'consulta 05/11/2026',
  'beber água de hora em hora',
  'tomar remédio às 8 e às 20',
  'pagar contas dia 5 e dia 20',
  '',
  '   ',
];

void main() {
  corpus.forEach((grupo, casos) {
    group(grupo, () {
      for (final (frase, titulo, :data, :hora, :repeticao) in casos) {
        test(frase, () {
          final lido = lerFrase(frase, agora);
          expect(lido.titulo, titulo, reason: 'título');
          expect(lido.data, data, reason: 'data');
          expect(lido.hora, hora, reason: 'hora');
          expect(lido.repeticao, repeticao, reason: 'repetição');
          expect(lido.duvidas, isEmpty, reason: 'dúvidas');
        });
      }
    });
  });

  group('com dúvida', () {
    for (final frase in comDuvida) {
      test('"$frase"', () {
        expect(lerFrase(frase, agora).duvidas, isNotEmpty);
      });
    }

    test('ainda assim, lê o que deu para ler', () {
      final lido = lerFrase('dentista sexta ou sábado', agora);
      expect(lido.titulo, 'Dentista');
      expect(lido.data, d(4, 12));
      expect(lido.duvidas, ['Tem mais de uma data.']);
      expect(lerFrase('amanhã às 9', agora).duvidas, ['Faltou o que lembrar.']);
    });
  });

  group('o relógio muda a leitura', () {
    test('"às 7" depois das 19h é amanhã de manhã', () {
      final lido = lerFrase('ligar às 7', DateTime(2026, 11, 28, 20));
      expect(lido.data, d(29, 11));
      expect(lido.hora, h(7));
    });

    test('"sexta da semana que vem" numa quarta pula a sexta desta semana', () {
      final quarta = DateTime(2026, 11, 25, 9);
      expect(lerFrase('médico sexta da semana que vem', quarta).data, d(4, 12));
      expect(lerFrase('médico sexta', quarta).data, d(27, 11));
    });

    test('"sexta" numa sexta é a da semana que vem', () {
      expect(lerFrase('feira sexta', DateTime(2026, 11, 27, 9)).data, d(4, 12));
    });

    test('"todo dia 31" num mês de 30 dias cai no último dia', () {
      final lido = lerFrase('fechar o caixa todo dia 31', agora);
      expect(lido.repeticao, TodoMes(31));
      expect(lido.data, d(30, 11));
    });

    test('"29 de fevereiro" vai para o próximo ano bissexto', () {
      expect(lerFrase('festa 29 de fevereiro', agora).data, d(29, 2, 2028));
    });
  });

  group('lerQuando (#21)', () {
    test('a data, a hora e os trechos usados', () {
      final lido = lerQuando('dentista sexta às 9h', agora);
      expect(lido.data, d(4, 12));
      expect(lido.hora, h(9));
      expect(lido.trechos, ['sexta às 9h']);
      expect(lido.duvidas, isEmpty);
    });

    test('sem data nem hora', () {
      final lido = lerQuando('comprar pão', agora);
      expect(lido.data, isNull);
      expect(lido.hora, isNull);
      expect(lido.trechos, isEmpty);
    });
  });

  group('lerRepeticao (#22)', () {
    test('os dias ditos', () {
      final lido = lerRepeticao(
        'academia toda segunda e quarta',
        ancora: d(30, 11),
      );
      expect(lido.repeticao, TodaSemana({1, 3}));
      expect(lido.trechos, ['toda segunda e quarta']);
    });

    test('o que faltar vem da âncora', () {
      expect(
        lerRepeticao('todo mês', ancora: d(15, 12)).repeticao,
        TodoMes(15),
      );
      expect(
        lerRepeticao('toda semana', ancora: d(1, 12)).repeticao,
        TodaSemana({2}),
      );
      expect(
        lerRepeticao('todo ano', ancora: d(12, 6)).repeticao,
        TodoAno(6, 12),
      );
    });

    test('"sexta" sozinha não repete', () {
      expect(lerRepeticao('feira sexta', ancora: d(4, 12)).repeticao, isNull);
      expect(lerRepeticao('comprar pão', ancora: d(4, 12)).repeticao, isNull);
    });
  });

  test('é rápido: menos de 5 ms por frase, em média (a meta do #19)', () {
    final frases = [
      for (final casos in corpus.values) ...casos.map((c) => c.$1),
      ...comDuvida,
    ];
    for (final frase in frases) {
      lerFrase(frase, agora); // aquece
    }
    const voltas = 10;
    final relogio = Stopwatch()..start();
    for (var i = 0; i < voltas; i++) {
      for (final frase in frases) {
        lerFrase(frase, agora);
      }
    }
    final porFrase = relogio.elapsedMicroseconds / (voltas * frases.length);
    expect(porFrase, lessThan(5000), reason: '$porFrase µs por frase');
  });
}
