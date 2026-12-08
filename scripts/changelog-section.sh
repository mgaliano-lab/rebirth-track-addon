#!/usr/bin/env bash
# Imprime una parte de la versión de CHANGELOG.md (formato en scripts/changelog-check.sh):
#   scripts/changelog-section.sh 0.2.0 public      → «Para todos» (lo que se anuncia en Discord)
#   scripts/changelog-section.sh 0.2.0 technical   → «Técnico»
#   scripts/changelog-section.sh 0.2.0 all         → las dos, con sus títulos (notas del release)
# Con --since-release (para un release final): junta todas las versiones desde el último release
# final (el tag vX.Y.Z más nuevo sin -pre, anterior a esta) hasta esta, así no se pierde nada de lo
# que fue saliendo en las de prueba. Con --since X.Y.Z se elige desde cuál (sin incluirla).
set -euo pipefail
cd "$(dirname "$0")/.."
v="${1:?versión}"; part="${2:-all}"; mode="${3:-}"; since="${4:-}"
case "$part" in public) want="Para todos" ;; technical) want="Técnico" ;; all) want="" ;; *) echo "parte: public|technical|all" >&2; exit 2 ;; esac

# Una parte de una versión (sin títulos de versión).
section() { # $1 versión, $2 parte buscada ("" = todas, con sus ###)
  awk -v v="$1" -v want="$2" '
    /^## / { on = (index($0, "## [" v "] ") == 1); next }
    !on { next }
    /^### / { sec = substr($0, 5); sub(/[ \t]+$/, "", sec); if (want == "") print; next }
    want == "" || sec == want { print }
  ' CHANGELOG.md | sed -e '/./,$!d' | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
}
newer() { [[ "$1" != "$2" && "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1)" == "$1" ]]; } # $1 > $2

if [[ "$mode" == "--since-release" || "$mode" == "--since" ]]; then
  if [[ "$mode" == "--since-release" ]]; then
    # Tags del remoto (en CI el checkout no los trae); si no hay red, los locales.
    tags=$( { git ls-remote --tags --refs origin 'v*' 2>/dev/null | sed 's#.*refs/tags/##' || true; git tag -l 'v*'; } \
      | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sed 's/^v//' | sort -uV)
    since=""
    for t in $tags; do newer "$v" "$t" && since="$t"; done
  fi
  versions=()
  while read -r x; do
    [[ -n "$x" ]] || continue
    if [[ "$x" == "$v" ]] || { newer "$v" "$x" && { [[ -z "$since" ]] || newer "$x" "$since"; }; }; then versions+=("$x"); fi
  done < <(sed -n 's/^## \[\([0-9.]*\)\].*/\1/p' CHANGELOG.md)
  [[ ${#versions[@]} -gt 0 ]] || { echo "CHANGELOG.md no tiene la versión $v" >&2; exit 1; }
  if [[ ${#versions[@]} -eq 1 ]]; then exec "$0" "$v" "$part"; fi
  # Lo de los jugadores, todo junto (de lo más nuevo a lo más viejo); lo técnico, por versión.
  pub=""; tech=""
  for x in "${versions[@]}"; do
    p=$(section "$x" "Para todos"); [[ -n "$p" ]] && pub+="$p"$'\n'
    t=$(section "$x" "Técnico"); [[ -n "$t" ]] && tech+=$'\n'"#### $x"$'\n'"$t"$'\n'
  done
  first="${versions[${#versions[@]}-1]}"
  case "$part" in
    public) out="$pub" ;;
    technical) out="${tech#$'\n'}" ;;
    all) out="Incluye todo lo de las versiones de prueba desde la ${first} hasta la ${v}."$'\n\n'"### Para todos"$'\n'"$pub"$'\n'"### Técnico"$'\n'"${tech#$'\n'}" ;;
  esac
  out=$(printf '%s' "$out" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')
else
  out=$(section "$v" "$want")
fi
[[ -n "${out//[$'\n ']/}" ]] || { echo "CHANGELOG.md no tiene «$part» para la versión $v" >&2; exit 1; }
printf '%s\n' "$out"
