#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Recipients)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS "$BASE_URL/recipient/attributes" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  | jq .
