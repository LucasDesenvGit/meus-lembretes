# 0006. Cache do Gradle na CI pela setup-java, sem a setup-gradle

- **Status:** Aceita
- **Data:** 2026-11-29
- **Relacionadas:** [0002](0002-app-flutter-so-android-sem-servidor.md)

## Contexto

Na CI, o passo que gera o `.apk` levava de 174 a 214 s, e uns 72 s disso eram o Gradle baixando a si mesmo e os plugins do Android, porque o runner do GitHub começa vazio a cada execução (#25). O repositório é público: os minutos da CI não custam nada, e o cache do GitHub tem 10 GB por repositório sem custo (só cobra acima disso quem cadastra um pagamento e aumenta o limite).

## Alternativas consideradas

- **`gradle/actions/setup-gradle`, com o cache padrão ("Enhanced Caching"):** o cache mais esperto (entradas por parte, limpeza); mas o componente de cache é **proprietário, de código fechado**, sob os Termos de Uso da Gradle, e a própria Gradle diz que pode cobrar de uso comercial grande no futuro.
- **`setup-gradle` com `cache-provider: basic`:** aberto (MIT); mas é uma action a mais para fazer o mesmo que o item abaixo, como a documentação dela diz.
- **`cache: gradle` da `actions/setup-java`:** a action já está no workflow; guarda `~/.gradle/caches` e `~/.gradle/wrapper` com a chave pelos arquivos do Gradle (`*.gradle*`, `gradle-wrapper.properties`).
- **Sem cache:** nada a manter; mas cada PR espera o download de novo.

## Decisão

Usamos o **`cache: gradle` da `actions/setup-java`**, uma linha no workflow, sem action nova e sem código fechado.

## Consequências

- **Positivas:** menos espera em todo PR; nenhuma dependência nem termo de uso novo.
- **Negativas:**
  - mudou um arquivo do Gradle (versão do Gradle, do plugin do Android, `build.gradle.kts`), a chave muda e a próxima execução baixa tudo de novo;
  - a execução que grava o cache leva uns segundos a mais;
  - cache de um PR só serve àquele PR; os outros usam o do `develop`, gravado no push depois do merge;
  - um cache corrompido faz a CI falhar: apague com `gh cache delete --all` e rode de novo.
- **Na prática:** não troque pela `setup-gradle` sem uma ADR nova; o Dependabot e guias de fora costumam sugeri-la.
