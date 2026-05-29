#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Recipients)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
LIMIT="${MASSIVA_LIMIT:-10}"
OFFSET="${MASSIVA_OFFSET:-0}"
TAG_QS="${MASSIVA_TAG:+&tag=$MASSIVA_TAG}"

curl -sS "$BASE_URL/recipient/recipients?limit=$LIMIT&offset=$OFFSET$TAG_QS" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  | jq .
