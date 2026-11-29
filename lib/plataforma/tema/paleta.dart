import 'package:material_ui/material_ui.dart';

/// As cores do app, as mesmas do financas-local (`src/frontend/src/styles.css`
/// de lá), para os dois apps parecerem da mesma família (Nielsen 4).
/// O contraste de cada par é conferido em `test/plataforma/tema_test.dart`
/// (WCAG 2.2, 1.4.3 e 1.4.11).
class Paleta {
  const Paleta({
    required this.fundo,
    required this.superficie,
    required this.superficie2,
    required this.linha,
    required this.borda,
    required this.texto,
    required this.textoForte,
    required this.textoSuave,
    required this.primaria,
    required this.primariaTexto,
    required this.primariaSuave,
    required this.primariaForte,
    required this.positivo,
    required this.positivoSuave,
    required this.negativo,
    required this.negativoSuave,
    required this.alerta,
    required this.alertaSuave,
  });

  final Color fundo;
  final Color superficie;
  final Color superficie2;

  /// Divisória entre itens: decorativa, sem exigência de contraste.
  final Color linha;

  /// Borda de campo e do círculo de concluir: 3:1 com o que está ao lado.
  final Color borda;

  final Color texto;
  final Color textoForte;
  final Color textoSuave;
  final Color primaria;
  final Color primariaTexto;
  final Color primariaSuave;
  final Color primariaForte;
  final Color positivo;
  final Color positivoSuave;
  final Color negativo;
  final Color negativoSuave;
  final Color alerta;
  final Color alertaSuave;

  static const claro = Paleta(
    fundo: Color(0xFFF5F4FA),
    superficie: Color(0xFFFFFFFF),
    superficie2: Color(0xFFEFEEF7),
    linha: Color(0xFFE8E6F1),
    borda: Color(0xFF8C89A6),
    texto: Color(0xFF2B2939),
    textoForte: Color(0xFF1D1B2B),
    textoSuave: Color(0xFF67647F),
    primaria: Color(0xFF6267DA),
    primariaTexto: Color(0xFFFFFFFF),
    primariaSuave: Color(0xFFEDECFE),
    primariaForte: Color(0xFF5559C4),
    positivo: Color(0xFF1B7550),
    positivoSuave: Color(0xFFE3F6EC),
    negativo: Color(0xFFB23A52),
    negativoSuave: Color(0xFFFDE9ED),
    alerta: Color(0xFF8C5B0A),
    alertaSuave: Color(0xFFFDF3DC),
  );

  static const escuro = Paleta(
    fundo: Color(0xFF13121A),
    superficie: Color(0xFF1B1A25),
    superficie2: Color(0xFF24232F),
    linha: Color(0xFF2E2D3E),
    borda: Color(0xFF8A87A3),
    texto: Color(0xFFE4E2F0),
    textoForte: Color(0xFFF7F6FD),
    textoSuave: Color(0xFF9B98B4),
    primaria: Color(0xFFA3A6FF),
    primariaTexto: Color(0xFF16152A),
    primariaSuave: Color(0xFF2A2950),
    primariaForte: Color(0xFFBCBFFF),
    positivo: Color(0xFF7FD9AD),
    positivoSuave: Color(0xFF1B3027),
    negativo: Color(0xFFFF9DB0),
    negativoSuave: Color(0xFF3A2029),
    alerta: Color(0xFFF3C56F),
    alertaSuave: Color(0xFF342B17),
  );
}
