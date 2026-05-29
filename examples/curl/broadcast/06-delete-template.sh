#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Broadcasts)}"
: "${MASSIVA_TEMPLATE_ID:?set MASSIVA_TEMPLATE_ID}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -X DELETE "$BASE_URL/broadcast/templates/${MASSIVA_TEMPLATE_ID}" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -o /dev/null -w "HTTP %{http_code}\n"
