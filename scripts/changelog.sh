#!/usr/bin/env bash
# As notas de versão a partir do changelog (ADR 0004, #11).
#
#   scripts/changelog.sh juntar        os arquivos de changelog.d/, juntos por tipo
#   scripts/changelog.sh secao X.Y.Z   a seção da versão X.Y.Z do CHANGELOG.md
#
# Com --sem-tecnico (depois do comando), tira as linhas "  - Técnico: ...",
# como nas notas do Release.
set -euo pipefail
cd "$(dirname "$0")/.."

comando="${1:-}"
shift || true

sem_tecnico() {
  if [[ " $* " == *" --sem-tecnico "* ]]; then
    grep -v '^  - Técnico:' || true
  else
    cat
  fi
}

case "$comando" in
  juntar)
    # Um título por tipo, na ordem do changelog.d/LEIA-ME.md, com as entradas
    # de todos os arquivos (em ordem alfabética do nome do arquivo).
    arquivos=$(find changelog.d -maxdepth 1 -name '*.md' ! -name 'LEIA-ME.md' | sort)
    if [[ -z "$arquivos" ]]; then
      echo "Nenhum arquivo em changelog.d/." >&2
      exit 1
    fi
    primeiro=1
    for tipo in "Funcionalidades" "Correções" "Publicação e documentação"; do
      # shellcheck disable=SC2086
      entradas=$(awk -v tipo="### $tipo" '
        /^### / { dentro = ($0 == tipo); next }
        dentro && NF { print }
      ' $arquivos)
      [[ -z "$entradas" ]] && continue
      [[ $primeiro -eq 0 ]] && echo
      echo "### $tipo"
      echo "$entradas"
      primeiro=0
    done | sem_tecnico "$@"
    ;;
  secao)
    versao="${1:?informe a versão: scripts/changelog.sh secao X.Y.Z}"
    shift
    saida=$(awk -v cabeca="## [$versao]" '
      index($0, cabeca) == 1 { dentro = 1; next }
      /^## \[/ && dentro { exit }
      dentro { print }
    ' CHANGELOG.md | sed -e '/./,$!d')
    if [[ -z "$saida" ]]; then
      echo "Sem a seção [$versao] no CHANGELOG.md." >&2
      exit 1
    fi
    echo "$saida" | sem_tecnico "$@"
    ;;
  *)
    echo "Uso: scripts/changelog.sh juntar|secao X.Y.Z [--sem-tecnico]" >&2
    exit 2
    ;;
esac
