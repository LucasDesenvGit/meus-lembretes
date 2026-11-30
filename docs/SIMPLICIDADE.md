# Simples e enxuto

A régua do projeto contra o over-engineering e o texto longo, a mesma do [financas-local](https://github.com/LucasDesenvGit/financas-local/blob/develop/docs/SIMPLICIDADE.md). O `CLAUDE.md` traz o resumo; aqui fica o detalhe.

**Por que existe:** no financas-local, uma frente cortou código e texto e outra, sem conhecer a régua, acrescentou mais do que foi cortado. Uma regra que só está numa issue não chega a uma sessão nova.

## A régua

É um app de celular, de uma pessoa só, sem servidor. Uma peça nova precisa se pagar **nesse** tamanho.

| Antes de criar | Pergunta |
|---|---|
| Classe abstrata, camada, interface | Já há um segundo uso real, fora do teste? Senão, função comum no arquivo de quem usa. |
| Código parecido com outro | Já existe em outro assunto? Reuse ou mova para `compartilhado/` ou `plataforma/`. |
| Pacote do pub ou plugin | O que ele faz que poucas linhas não fazem? Quanto pesa no `.apk`? Quem mantém? |
| Check de CI | Que falha de verdade ele pega? Um aviso não basta? |
| Texto | Já está escrito em outro lugar? Então só o link. |

## Exemplos de agora

- **Estado:** `ChangeNotifier` e `ValueNotifier` do Flutter, não Riverpod, Bloc ou Provider, enquanto uma tela não provar que precisa.
- **Navegação:** `Navigator` com duas abas, não `go_router`.
- **Banco:** `sqflite` com SQL escrito à mão, não um ORM com geração de código.
- **Ícones:** os do Material, que já vêm no Flutter, não um pacote de ícones.

## Limites do texto

- **ADR:** até ~1,5 mil palavras, só contexto, alternativas, decisão e consequências. Medições e passo a passo vão no PR.
- **README de pasta:** de 10 a 20 linhas: o que é, como rodar, e o link para o `docs/ARQUITETURA.md`.
- **Entrada do CHANGELOG (`changelog.d/`):** até ~60 palavras, o que muda para quem usa.
- **Tirar não é mover:** ao encurtar um documento, o histórico some (está no git); só a regra que ainda vale vai para o guia certo.

## Como medir

`wc -w` nos arquivos de texto; `flutter build apk --analyze-size` para o peso de um pacote novo; o tempo dos jobs com `gh run view <id> --json jobs`. O PR que corta ou acrescenta mostra o antes e o depois.
