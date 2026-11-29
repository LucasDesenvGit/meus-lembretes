#!/usr/bin/env bash
# Prepara a versão X.Y.Z para publicar (ADR 0004, #11). Rode numa branch
# release/X.Y.Z, criada do develop, com a árvore limpa:
#
#   scripts/publicar.sh X.Y.Z
#
# Ele junta o changelog.d/ numa seção "## [X.Y.Z] — data" do CHANGELOG.md, apaga
# os arquivos, troca a version: do pubspec.yaml e faz o commit
# "chore: versão X.Y.Z". O resto (PR para a main, a tag, a main de volta para o
# develop) está em CONTRIBUINDO.md, "Publicar uma versão".
set -euo pipefail
cd "$(dirname "$0")/.."

versao="${1:-}"
if [[ ! "$versao" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Uso: scripts/publicar.sh X.Y.Z (ex.: 0.2.0)" >&2
  exit 2
fi

ramo=$(git branch --show-current)
if [[ "$ramo" != "release/$versao" ]]; then
  echo "Rode na branch release/$versao (está em $ramo)." >&2
  exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
  echo "A árvore tem mudanças: faça o commit ou guarde antes." >&2
  exit 1
fi
if grep -q "^## \[$versao\]" CHANGELOG.md; then
  echo "O CHANGELOG.md já tem a versão $versao." >&2
  exit 1
fi

notas=$(bash scripts/changelog.sh juntar)

# A seção nova entra antes da primeira versão (ou no fim, se for a primeira).
secao=$(printf '## [%s] — %s\n\n%s\n' "$versao" "$(date +%F)" "$notas")
awk -v secao="$secao" '
  !feito && /^## \[/ { print secao; print ""; feito = 1 }
  { print }
  END { if (!feito) { print ""; print secao } }
' CHANGELOG.md > CHANGELOG.md.novo
mv CHANGELOG.md.novo CHANGELOG.md

find changelog.d -maxdepth 1 -name '*.md' ! -name 'LEIA-ME.md' -exec git rm -q {} +

# O número de build fica: a CI o troca pela contagem de commits (ADR 0004).
sed -i -E "s/^version: [0-9]+\.[0-9]+\.[0-9]+/version: $versao/" pubspec.yaml

git add CHANGELOG.md pubspec.yaml
git commit -q -m "chore: versão $versao"
echo "Pronto: commit \"chore: versão $versao\". Agora: PR de release/$versao para a main."
