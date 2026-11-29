import 'repeticao.dart';

/// A hora de um lembrete, no relógio de parede (de 00:00 a 23:59).
typedef HoraDoDia = ({int horas, int minutos});

/// Um lembrete (#5). Data e hora são as do relógio de parede, sem fuso
/// (ADR 0003): o das 8h continua às 8h se o celular trocar de fuso.
class Lembrete {
  Lembrete({
    this.id,
    required this.titulo,
    this.nota,
    this.data,
    this.hora,
    this.concluidoEm,
    this.adiadoPara,
    this.repeticao,
    this.origem,
    required this.criadoEm,
  }) {
    if (titulo.trim().isEmpty) {
      throw ArgumentError.value(
        titulo,
        'titulo',
        'o título não pode ficar vazio',
      );
    }
    if (repeticao != null && data == null) {
      throw ArgumentError.value(repeticao, 'repeticao', 'repetição sem data');
    }
    if (hora != null && data == null) {
      throw ArgumentError.value(hora, 'hora', 'hora sem data');
    }
  }

  /// `null` enquanto o lembrete não foi gravado.
  final int? id;
  final String titulo;
  final String? nota;

  /// Só o dia (a hora do [DateTime] é 0:00); `null` é tarefa sem data.
  final DateTime? data;

  /// `null` é o dia todo.
  final HoraDoDia? hora;

  /// `null` enquanto está pendente.
  final DateTime? concluidoEm;

  /// Para quando o aviso foi adiado na notificação (#8); `null` é na hora marcada.
  final DateTime? adiadoPara;

  /// Como se repete (#9); `null` é "não repete".
  final Repeticao? repeticao;

  /// Na vez feita de um lembrete que se repete, o id dele (#38): desmarcar a
  /// vez feita o traz de volta para aquele dia. `null` nos outros.
  final int? origem;
  final DateTime criadoEm;

  bool get concluido => concluidoEm != null;

  @override
  bool operator ==(Object other) =>
      other is Lembrete &&
      other.id == id &&
      other.titulo == titulo &&
      other.nota == nota &&
      other.data == data &&
      other.hora == hora &&
      other.concluidoEm == concluidoEm &&
      other.adiadoPara == adiadoPara &&
      other.repeticao == repeticao &&
      other.origem == origem &&
      other.criadoEm == criadoEm;

  @override
  int get hashCode => Object.hash(
    id,
    titulo,
    nota,
    data,
    hora,
    concluidoEm,
    adiadoPara,
    repeticao,
    origem,
    criadoEm,
  );

  @override
  String toString() =>
      'Lembrete($id, "$titulo", ${data == null ? 'sem data' : dataParaTexto(data!)}'
      '${hora == null ? '' : ' ${horaParaTexto(hora!)}'}'
      '${concluido ? ', concluído' : ''})';
}

// Como data e hora vão para o banco: texto ISO 8601, sem fuso (ADR 0003).

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

/// `2026-11-28`.
String dataParaTexto(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-'
    '${_doisDigitos(data.month)}-${_doisDigitos(data.day)}';

/// O contrário de [dataParaTexto]; recusa o que não for um dia que existe.
DateTime textoParaData(String texto) {
  final partes = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(texto);
  if (partes == null) {
    throw FormatException('data fora do formato AAAA-MM-DD', texto);
  }
  final data = DateTime(
    int.parse(partes[1]!),
    int.parse(partes[2]!),
    int.parse(partes[3]!),
  );
  if (dataParaTexto(data) != texto) {
    throw FormatException('dia que não existe', texto);
  }
  return data;
}

/// `08:05`.
String horaParaTexto(HoraDoDia hora) =>
    '${_doisDigitos(hora.horas)}:${_doisDigitos(hora.minutos)}';

/// O contrário de [horaParaTexto]; recusa hora fora de 00:00 a 23:59.
HoraDoDia textoParaHora(String texto) {
  final partes = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(texto);
  final horas = partes == null ? -1 : int.parse(partes[1]!);
  final minutos = partes == null ? -1 : int.parse(partes[2]!);
  if (horas < 0 || horas > 23 || minutos < 0 || minutos > 59) {
    throw FormatException('hora fora de 00:00 a 23:59', texto);
  }
  return (horas: horas, minutos: minutos);
}

/// `2026-11-28T09:30:15`, sem as frações de segundo.
String instanteParaTexto(DateTime instante) =>
    '${dataParaTexto(instante)}T${_doisDigitos(instante.hour)}:'
    '${_doisDigitos(instante.minute)}:${_doisDigitos(instante.second)}';

/// O contrário de [instanteParaTexto], na hora local.
DateTime textoParaInstante(String texto) {
  final instante = DateTime.tryParse(texto);
  if (instante == null ||
      instante.isUtc ||
      instanteParaTexto(instante) != texto) {
    throw FormatException(
      'instante fora do formato AAAA-MM-DDTHH:MM:SS',
      texto,
    );
  }
  return instante;
}
