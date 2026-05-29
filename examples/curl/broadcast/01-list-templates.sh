#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Broadcasts)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
LIMIT="${MASSIVA_LIMIT:-10}"
OFFSET="${MASSIVA_OFFSET:-0}"

curl -sS "$BASE_URL/broadcast/templates?limit=$LIMIT&offset=$OFFSET" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  | jq .
