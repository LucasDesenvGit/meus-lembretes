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
