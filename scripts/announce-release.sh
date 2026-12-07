#!/usr/bin/env bash
# Anuncia una versión en el canal de novedades de Discord a través del sitio, con lo de «Para todos»
# de CHANGELOG.md. Se autentica con el token OIDC de GitHub Actions (el job necesita
# `permissions: id-token: write`): el sitio verifica que viene de este repo y de su tag (o de main,
# para la Store). Si esa versión ya se anunció, el sitio contesta «already» y no repite.
#   scripts/announce-release.sh app 0.4.0
set -euo pipefail
cd "$(dirname "$0")/.."
product="${1:?producto: app|store|addon}"; version="${2:?versión}"
SITE="${REBIRTH_TRACK_SITE:-https://rebirthknights.fun}"
: "${ACTIONS_ID_TOKEN_REQUEST_URL:?falta el token OIDC: el job necesita permissions: id-token: write}"
token=$(curl -sS --fail-with-body -H "Authorization: Bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
  "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=rebirthknights.fun/releases" | jq -r .value)
# Todo lo que salió desde el último release (las de prueba incluidas). El sitio acepta hasta 8000
# caracteres: si se pasa, se corta en un ítem entero y se avisa que el resto está en las notas.
notes=$(scripts/changelog-section.sh "$version" public --since-release)
if (( ${#notes} > 7600 )); then
  notes=$(printf '%s\n' "$notes" | awk -v max=7500 '/^- / && n + length($0) > max { exit } { print; n += length($0) + 1 }')
  notes+=$'\n'"- …y más: el detalle completo está en las notas del release."
fi
body=$(jq -n --arg p "$product" --arg v "$version" --arg n "$notes" '{product: $p, version: $v, notes: $n}')
curl -sS --fail-with-body -X POST -H "Authorization: Bearer $token" -H 'Content-Type: application/json' \
  --data "$body" "$SITE/api/internal/releases"
echo
