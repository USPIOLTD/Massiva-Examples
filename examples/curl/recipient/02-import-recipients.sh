#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Recipients)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 48732231255)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
TAG="${MASSIVA_TAG:-demo}"
TYPE="${MASSIVA_IMPORT_TYPE:-ENRICH}"   # ENRICH | OVERWRITE | NOT_IMPORT

curl -sS -X POST "$BASE_URL/recipient/recipients" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "recipients": [
    { "name": "Alice", "phoneNumber": "${MASSIVA_TO}", "tags": ["${TAG}"], "attributes": { "Age": 30 } }
  ],
  "tag":  "${TAG}",
  "type": "${TYPE}"
}
EOF
