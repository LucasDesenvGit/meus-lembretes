# 0010. O .apk assinado pela CI, com a chave nos segredos, e publicado no Release

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md), [0004](0004-versao-na-publicacao-e-changelog-um-arquivo-por-pr.md)

## Contexto

Sem loja de aplicativos, o app vai do GitHub direto para o celular (#11). O Android só instala uma versão nova por cima da antiga se as duas tiverem a **mesma assinatura**: a chave precisa ser sempre a mesma e não pode vazar. A versão de release também não pode ter a permissão `INTERNET` (ADR 0002).

## Alternativas consideradas

- **Assinar na máquina do autor e subir o `.apk` à mão:** sem segredo no GitHub; mas cada publicação depende de um computador e de passos à mão, e nada confere a permissão nem a assinatura.
- **A chave no repositório, criptografada:** a CI acha sozinha; mas a chave fica num repositório público, protegida só por uma senha.
- **Google Play App Signing:** o Google guarda a chave; mas pede publicar na Play Store, que o app não usa.
- **A CI assina, com a chave nos segredos do GitHub:** a chave nunca aparece no repositório nem no log, e a mesma CI que gera confere o `.apk` antes de publicar.

## Decisão

A CI assina, pelo workflow **Versão** (`.github/workflows/versao.yml`):
- **A chave:** é RSA 4096, válida por 10000 dias. Fica nos segredos `ASSINATURA_JKS_BASE64`, `ASSINATURA_SENHA` e `ASSINATURA_ALIAS`. Na CI, ela vira o `android/key.properties`, ignorado pelo git. Sem o arquivo (na máquina de quem desenvolve), o Gradle assina com a chave de depuração.
- **Antes de publicar,** o workflow confere que cada `.apk` foi assinado com o certificado do app (impressão digital no workflow e no README) e que nenhum pede `INTERNET`. Se algo falhar, nada é publicado.
- **Na tag `vX.Y.Z`** (na `main`, depois do `scripts/publicar.sh`), publica o Release com o `.apk` de 64 bits, o de 32 bits (celulares antigos), o `SHA256SUMS.txt` e as notas do `CHANGELOG.md`.
- **No push do `develop`,** publica a pré-versão `desenvolvimento`, com o mesmo `.apk` assinado do commit (*julgamento próprio*). Ela é trocada a cada merge, para testar no celular antes de publicar.
- **O número de build** é a contagem de commits, como diz a ADR 0004. O nome é `X.Y.Z` na tag e `X.Y.Z-dev.N` no `develop`.

## Consequências

- **Positivas:**
  - publicar é uma tag;
  - a assinatura e a falta de `INTERNET` são conferidas a cada `.apk`;
  - quem baixa confere o arquivo pelo `SHA256SUMS.txt` e o certificado pela impressão digital do README;
  - a pré-versão deixa testar no celular sem publicar.
- **Negativas:**
  - **perder a chave** impede atualizar o app instalado (seria preciso desinstalar e importar a cópia de segurança). A chave fica fora do repositório e precisa de cópia em dois lugares;
  - quem tem acesso de escrita aos segredos do repositório pode assinar;
  - cada merge no `develop` gera mais um `.apk` de release na CI (uns 5 minutos de runner, de graça em repositório público);
  - o Play Protect avisa que o app é de fonte desconhecida (o README explica).
- **Na prática:** o passo a passo de publicar está no `CONTRIBUINDO.md` ("Publicar uma versão"); o de instalar, no `README.md`.
