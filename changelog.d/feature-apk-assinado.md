### Publicação e documentação
- **Instalar pelo Release** (#11). O app sai assinado, pronto para instalar no celular a partir da página de Releases do GitHub, e cada versão nova instala por cima da anterior sem perder os lembretes. O README tem o passo a passo e como conferir que o arquivo é o original.
  - Técnico: workflow Versão (.github/workflows/versao.yml), scripts/publicar.sh e a chave nos segredos do GitHub (ADR 0010).
