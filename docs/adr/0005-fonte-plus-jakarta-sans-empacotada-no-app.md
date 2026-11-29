# 0005. Fonte Plus Jakarta Sans empacotada no app

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md)

## Contexto

No protótipo da #3, o autor aprovou (29/11/2026) a **Plus Jakarta Sans**, entre ela, a Inter e a Roboto. O app não usa a internet (ADR 0002), então a fonte não pode ser baixada na hora. Ela é distribuída pela licença SIL Open Font License 1.1, que permite embutir a fonte num app desde que o aviso de copyright e a licença vão junto.

## Alternativas consideradas

- **Roboto, a fonte do Android:** não pesa nada no `.apk`; mas foi a opção não escolhida, e o visual fica igual ao de qualquer app.
- **Pacote `google_fonts`:** baixa a fonte na primeira vez e guarda; mas pede a permissão `INTERNET` (contra a ADR 0002) e é uma dependência a mais.
- **Um arquivo variável (`PlusJakartaSans[wght].ttf`):** todos os pesos num arquivo só; mas não conferimos se o `fontWeight` do Flutter aciona o eixo de peso dele em todo Android (*inferido*, não testado), e um peso errado aparece calado.
- **Cinco arquivos estáticos, de 400 a 800:** cada peso usado pelas telas é um arquivo, sem surpresa.

## Decisão

Empacotamos os cinco pesos estáticos da Plus Jakarta Sans (400, 500, 600, 700 e 800), do repositório dos autores ([tokotype/PlusJakartaSans](https://github.com/tokotype/PlusJakartaSans)), em `assets/fontes/`, declarados no `pubspec.yaml` e usados pelo tema inteiro. A licença (`OFL.txt`) vai junto e aparece em Ajustes › Licenças.

## Consequências

- **Positivas:** o visual aprovado sem internet; a mesma letra em todo celular, qualquer que seja a fonte do aparelho.
- **Negativas:**
  - uns 650 KB a mais no app (5 × ~129 KB), dentro da meta de 20 MB do `docs/ARQUITETURA.md`;
  - peso novo (300, 900, itálico) é arquivo novo, e pesa mais;
  - os testes do Flutter desenham com uma fonte de teste, não com esta: o tamanho real do texto só se vê no celular.
- **Na prática:**
  - use os pesos de 400 a 800; outro peso pede o arquivo e uma linha no `pubspec.yaml` (o teste `test/plataforma/fonte_test.dart` confere os cinco);
  - não apague o `assets/fontes/OFL.txt` nem a chamada `registrarLicencas()` do `main.dart`: é a condição da licença.
