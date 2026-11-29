# 0001. Registrar decisões de arquitetura em ADRs

- **Status:** Aceita
- **Data:** 2026-11-28

## Contexto

O projeto começa com o mesmo jeito de trabalhar do [financas-local](https://github.com/LucasDesenvGit/financas-local), onde as ADRs explicam o porquê de cada escolha (a ADR 0001 de lá). Boa parte do código é escrita com o Claude Code, que só respeita uma decisão se ela estiver escrita num lugar que ele consulta.

## Alternativas consideradas

- **Só o `docs/ARQUITETURA.md`**: um arquivo só; mas mistura o estado atual com a justificativa, e o histórico da decisão se perde a cada edição.
- **Wiki do GitHub**: fácil de editar; mas fica fora do PR da mudança, e o Claude Code não lê.
- **ADRs em Markdown no repositório**: um arquivo por decisão, versionado com o código.

## Decisão

Registramos cada decisão de arquitetura como uma ADR em `docs/adr/`, no formato do [0000-modelo.md](0000-modelo.md), no mesmo PR da mudança. O `CLAUDE.md` manda o Claude Code ler as ADRs do assunto antes de mudar e criar ou atualizar a correspondente.

## Consequências

- **Positivas:** o motivo de cada escolha fica junto do código e é revisado no PR; as decisões trocadas continuam legíveis.
- **Negativas:** mais um texto para manter; ADR desatualizada engana mais que ADR nenhuma, então a revisão do PR precisa conferir.
- **Na prática:** o `docs/ARQUITETURA.md` descreve o estado atual e aponta para as ADRs; o `docs/adr/README.md` diz quando escrever uma e guarda o índice; o modelo do PR pergunta pela ADR.
