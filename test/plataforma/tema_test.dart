import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meus_lembretes/plataforma/tema/paleta.dart';

/// Razão de contraste da WCAG 2.2 entre duas cores.
double contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (maior, menor) = la > lb ? (la, lb) : (lb, la);
  return (maior + 0.05) / (menor + 0.05);
}

void main() {
  test('a conta de contraste bate com a da WCAG (preto no branco é 21:1)', () {
    expect(
      contraste(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
  });

  for (final (nome, p) in [
    ('claro', Paleta.claro),
    ('escuro', Paleta.escuro),
  ]) {
    group('paleta $nome', () {
      final textos = <String, (Color, Color)>{
        'texto sobre o fundo': (p.texto, p.fundo),
        'texto sobre a superfície': (p.texto, p.superficie),
        'texto forte sobre a superfície': (p.textoForte, p.superficie),
        'texto suave sobre o fundo': (p.textoSuave, p.fundo),
        'texto suave sobre a superfície': (p.textoSuave, p.superficie),
        'texto da primária sobre a primária': (p.primariaTexto, p.primaria),
        'primária forte sobre a primária suave': (
          p.primariaForte,
          p.primariaSuave,
        ),
        'primária sobre a superfície': (p.primaria, p.superficie),
        'negativo sobre a superfície': (p.negativo, p.superficie),
        'negativo sobre o negativo suave': (p.negativo, p.negativoSuave),
        'positivo sobre a superfície': (p.positivo, p.superficie),
        'alerta sobre o alerta suave': (p.alerta, p.alertaSuave),
      };
      textos.forEach((caso, cores) {
        test('$caso tem ao menos 4,5:1 (WCAG 1.4.3)', () {
          expect(contraste(cores.$1, cores.$2), greaterThanOrEqualTo(4.5));
        });
      });

      test(
        'a borda tem ao menos 3:1 com o fundo e a superfície (WCAG 1.4.11)',
        () {
          expect(contraste(p.borda, p.superficie), greaterThanOrEqualTo(3));
          expect(contraste(p.borda, p.fundo), greaterThanOrEqualTo(3));
        },
      );

      test('o texto do cartão de resumo tem 4,5:1 em todo o degradê', () {
        for (final parada in p.destaque) {
          expect(contraste(p.destaqueTexto, parada), greaterThanOrEqualTo(4.5));
          expect(contraste(p.destaqueSuave, parada), greaterThanOrEqualTo(4.5));
        }
      });

      test(
        'o círculo de feito e o visto dentro dele têm 3:1 (WCAG 1.4.11)',
        () {
          expect(
            contraste(p.positivoTexto, p.positivo),
            greaterThanOrEqualTo(3),
          );
          expect(contraste(p.positivo, p.superficie), greaterThanOrEqualTo(3));
          expect(contraste(p.negativo, p.superficie), greaterThanOrEqualTo(3));
        },
      );
    });
  }
}
