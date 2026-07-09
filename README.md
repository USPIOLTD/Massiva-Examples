# Massiva API — examples

Runnable examples for the **Massiva** messaging and BackOffice APIs: curl scripts, Postman collections, a local webhook receiver, and an end-to-end walk-through.

**Full documentation, API reference:** [Massiva Developer Portal](https://dev.massiva.com/)

**Client Portal:** [Client Portal](https://client.massiva.com/)

- **Base URL:** `https://client.massiva.com/api/v1`
- **Auth:** `X-API-Key` for OMNI / Broadcast / Recipients; `X-Private-Token` for Payments
- **API surfaces:** OMNI (transactional), Broadcast (campaigns), Recipients (contacts), Payments (BackOffice)

## Quick start

### Transactional / OTP (OMNI)

```bash
export MASSIVA_API_KEY=...
bash examples/curl/01-list-channels.sh
bash examples/curl/02-list-senders.sh
export MASSIVA_SMS_SENDER=MASSIVA MASSIVA_TO=905063565285
bash examples/curl/03-send-sms.sh
```

For a full end-to-end OMNI walk-through see [examples/happy-path.md](examples/happy-path.md).

### Mass campaign (Broadcast)

```bash
export MASSIVA_API_KEY=...
bash examples/curl/broadcast/01-list-templates.sh
bash examples/curl/broadcast/02-create-sms-template.sh
bash examples/curl/broadcast/03-launch-by-template.sh
```

### Manage contacts (Recipients)

```bash
export MASSIVA_API_KEY=...
bash examples/curl/recipient/01-list-attributes.sh
bash examples/curl/recipient/02-import-recipients.sh
bash examples/curl/recipient/03-list-recipients.sh
```

### Payments (BackOffice)

```bash
export MASSIVA_PRIVATE_TOKEN=...
bash examples/curl/payments/01-create-payment.sh
```

## What's in this repo

| Path | Description |
| ---- | ----------- |
| [`examples/curl/`](examples/curl/) | Runnable bash scripts — OMNI plus `broadcast/`, `recipient/`, `payments/` subfolders |
| [`examples/postman/massiva-omni.postman_collection.json`](examples/postman/massiva-omni.postman_collection.json) | OMNI Postman collection |
| [`examples/postman/massiva-broadcast-recipient-payments.postman_collection.json`](examples/postman/massiva-broadcast-recipient-payments.postman_collection.json) | Broadcast, Recipients and Payments Postman collection |
| [`examples/webhook-receiver/`](examples/webhook-receiver/) | Node/Express receiver for local OMNI and Broadcast webhook testing |
| [`examples/happy-path.md`](examples/happy-path.md) | Copy-pasteable end-to-end OMNI walk-through |

See [`examples/curl/README.md`](examples/curl/README.md) for the full script index and environment variables.

## Project layout

```text
.
├── README.md
└── examples/
    ├── curl/                 ← runnable bash scripts
    ├── postman/              ← Postman collections
    ├── webhook-receiver/     ← local Node/Express receiver
    └── happy-path.md         ← end-to-end OMNI walk-through
```

## Developer portal

Endpoint reference, authentication guides, channel docs, webhooks, and Postman/curl downloads live on the [Massiva Developer Portal](https://dev.massiva.com/). Request sandbox access there to get an API key and start building.
