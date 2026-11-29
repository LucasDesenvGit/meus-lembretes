### Funcionalidades
- **O app aprende a ler uma frase** (#21, #22, #23). "Me lembra de pagar a luz sexta às nove" vira o lembrete "Pagar a luz", na sexta, às 9:00; "academia toda segunda e quarta às 7" já sai repetindo. Tudo no celular, sem internet. A tela de falar chega com a #24.
  - Técnico: lib/lembretes/leitor_de_frase.dart (lerQuando, lerRepeticao, lerFrase), Dart puro com tabelas const e o corpus em test/lembretes/leitor_de_frase_test.dart.
