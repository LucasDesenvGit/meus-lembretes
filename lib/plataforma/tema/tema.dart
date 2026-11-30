import 'package:material_ui/material_ui.dart';

import 'paleta.dart';

/// A fonte do app, declarada no `pubspec.yaml` com os pesos de 400 a 800.
const familiaDaFonte = 'Plus Jakarta Sans';

/// O tema claro e o escuro, montados da [Paleta] (#4; docs/UI-UX.md).
/// As cores vão uma a uma no [ColorScheme], sem `fromSeed`, para ficarem
/// iguais às do financas-local.
ThemeData temaDoApp(Brightness brilho) {
  final p = brilho == Brightness.dark ? Paleta.escuro : Paleta.claro;
  final cores = ColorScheme(
    brightness: brilho,
    primary: p.primaria,
    onPrimary: p.primariaTexto,
    primaryContainer: p.primariaSuave,
    onPrimaryContainer: p.primariaForte,
    secondary: p.primariaForte,
    onSecondary: p.primariaTexto,
    secondaryContainer: p.primariaSuave,
    onSecondaryContainer: p.primariaForte,
    error: p.negativo,
    onError: brilho == Brightness.dark ? p.fundo : p.superficie,
    errorContainer: p.negativoSuave,
    onErrorContainer: p.negativo,
    surface: p.superficie,
    onSurface: p.textoForte,
    onSurfaceVariant: p.textoSuave,
    surfaceContainerLowest: p.superficie,
    surfaceContainerLow: p.superficie,
    surfaceContainer: p.superficie,
    surfaceContainerHigh: p.superficie2,
    surfaceContainerHighest: p.superficie2,
    surfaceTint: Colors.transparent,
    outline: p.borda,
    outlineVariant: p.linha,
    // A barra de aviso (Desfazer) usa as cores invertidas do tema.
    inverseSurface: p.textoForte,
    onInverseSurface: p.superficie,
    inversePrimary: brilho == Brightness.dark
        ? Paleta.claro.primariaForte
        : Paleta.escuro.primaria,
  );

  bool escolhido(Set<WidgetState> estados) =>
      estados.contains(WidgetState.selected);

  return ThemeData(
    colorScheme: cores,
    extensions: [p],
    scaffoldBackgroundColor: p.fundo,
    appBarTheme: AppBarTheme(
      backgroundColor: p.fundo,
      foregroundColor: p.textoForte,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    // Aprovada na #3 e empacotada no app (ADR 0005).
    fontFamily: familiaDaFonte,
    cardTheme: CardThemeData(
      color: p.superficie,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    // O "Novo lembrete" do protótipo: primária, canto 18 (#6).
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.primaria,
      foregroundColor: p.primariaTexto,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.superficie,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: p.borda,
    ),
    // Quadros e seletores na superfície, não no cinza do Material 3: sobre
    // ele, o texto dos botões na primária ficava com 4,08:1 (WCAG 1.4.3; #8).
    dialogTheme: DialogThemeData(backgroundColor: p.superficie),
    datePickerTheme: DatePickerThemeData(backgroundColor: p.superficie),
    timePickerTheme: TimePickerThemeData(backgroundColor: p.superficie),
    // Borda dos campos e dos atalhos com 3:1 sobre o fundo (WCAG 1.4.11).
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.primaria, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: WidgetStateBorderSide.resolveWith(
        (estados) =>
            BorderSide(color: escolhido(estados) ? p.primariaSuave : p.borda),
      ),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: p.textoForte,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: p.textoForte,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: p.texto),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.superficie,
      indicatorColor: p.primariaSuave,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: escolhido(estados) ? p.primariaForte : p.textoSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => TextStyle(
          fontSize: 12,
          fontWeight: escolhido(estados) ? FontWeight.w700 : FontWeight.w600,
          color: escolhido(estados) ? p.textoForte : p.textoSuave,
        ),
      ),
    ),
  );
}
