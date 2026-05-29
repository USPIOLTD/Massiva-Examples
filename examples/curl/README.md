# curl examples

Each script is self-contained and reads its config from environment variables. Common ones:

- `MASSIVA_API_KEY` — `X-API-Key` for OMNI / Broadcast / Recipients (with the right scopes).
- `MASSIVA_PRIVATE_TOKEN` — `X-Private-Token` for Payments (BackOffice; separate credential).
- `MASSIVA_BASE_URL` — default `https://client.massiva.com/api/v1`.
- API-specific variables documented at the top of each script.

Run from this directory:

```bash
export MASSIVA_API_KEY=...
bash 01-list-channels.sh
bash broadcast/01-list-templates.sh
bash recipient/01-list-attributes.sh
```

## OMNI (transactional)

| # | Script                          | Endpoint                                 | Purpose                                              |
| - | ------------------------------- | ---------------------------------------- | ---------------------------------------------------- |
| 1 | `01-list-channels.sh`           | `GET /channels`                          | Discover enabled channels                            |
| 2 | `02-list-senders.sh`            | `GET /senders`                           | Pick an Active Sender for the target channel         |
| 3 | `03-send-sms.sh`                | `POST /messages`                         | Send a plain SMS                                     |
| 4 | `04-send-whatsapp-template.sh`  | `POST /messages`                         | Send an approved WhatsApp template (OTP)             |
| 5 | `05-send-rcs.sh`                | `POST /messages`                         | Send an RCS text message                             |
| 6 | `06-send-omnimessage-fallback.sh` | `POST /omnimessages`                   | WA → SMS fallback cascade                            |
| 7 | `07-get-edrs-by-messageids.sh`  | `GET /edrs`                              | Bulk status lookup (up to 10 IDs)                    |
| 8 | `08-verify-otp-telegram.sh`     | `POST /messages` + `/messages/verification` | Send a Telegram Gateway OTP and verify the code   |
| 9 | `09-revoke-verification.sh`     | `POST /messages/revoke`                  | Revoke a pending Telegram Gateway OTP                |

> Channel availability — May 2026: only `03-send-sms.sh` and `08-verify-otp-telegram.sh` / `09-revoke-verification.sh` target activated channels. Scripts `04-send-whatsapp-template.sh`, `05-send-rcs.sh` and `06-send-omnimessage-fallback.sh` exercise channels scheduled for **Q3 2026** and will currently return errors at send time.

## Broadcast (mass / scheduled campaigns)

`MASSIVA_API_KEY` must have the **Broadcasts** scope.

| # | Script                                  | Endpoint                                   | Purpose                                              |
| - | --------------------------------------- | ------------------------------------------ | ---------------------------------------------------- |
| 1 | `broadcast/01-list-templates.sh`        | `GET /broadcast/templates`                 | List templates                                       |
| 2 | `broadcast/02-create-sms-template.sh`   | `POST /broadcast/templates`                | Create a minimal Fallback SMS template               |
| 3 | `broadcast/03-launch-by-template.sh`    | `POST /broadcast/broadcasts`               | Launch using a `templateId` + ad-hoc recipient       |
| 4 | `broadcast/04-launch-inline-sms.sh`     | `POST /broadcast/broadcasts`               | Launch with inline `payload` (no template)           |
| 5 | `broadcast/05-get-template.sh`          | `GET /broadcast/templates/{id}`            | Fetch a single template                              |
| 6 | `broadcast/06-delete-template.sh`       | `DELETE /broadcast/templates/{id}`         | Delete a template                                    |
| 7 | `broadcast/07-launch-inline-sms-bulk.sh` | `POST /broadcast/broadcasts`              | Launch an inline SMS broadcast to **multiple** numbers (comma-separated `MASSIVA_TO_LIST`) |

## Recipients (contacts / attributes / tags / filters)

`MASSIVA_API_KEY` must have the **Recipients** scope.

| # | Script                                  | Endpoint                                   | Purpose                                              |
| - | --------------------------------------- | ------------------------------------------ | ---------------------------------------------------- |
| 1 | `recipient/01-list-attributes.sh`       | `GET /recipient/attributes`                | List built-in + custom attributes                    |
| 2 | `recipient/02-import-recipients.sh`     | `POST /recipient/recipients`               | Bulk import / enrich contacts                        |
| 3 | `recipient/03-list-recipients.sh`       | `GET /recipient/recipients`                | List contacts (with optional `tag`)                  |
| 4 | `recipient/04-update-recipient.sh`      | `PUT /recipient/recipients`                | Update one contact                                   |
| 5 | `recipient/05-delete-recipient.sh`      | `DELETE /recipient/recipients`             | Delete one contact by phone or email                 |
| 6 | `recipient/06-list-tags.sh`             | `GET /recipient/tags`                      | List all tags in the company                         |
| 7 | `recipient/07-list-filters.sh`          | `GET /recipient/filters`                   | List saved recipient filters                         |

## Payments (BackOffice)

Requires `MASSIVA_PRIVATE_TOKEN` (not the regular API key).

| # | Script                                  | Endpoint                                   | Purpose                                              |
| - | --------------------------------------- | ------------------------------------------ | ---------------------------------------------------- |
| 1 | `payments/01-create-payment.sh`         | `POST /payments`                           | Register a new payment                               |
| 2 | `payments/02-get-payment.sh`            | `GET /payments/{id}`                       | Retrieve a payment                                   |
| 3 | `payments/03-update-payment.sh`         | `PUT /payments/{id}`                       | Update status / description                          |
| 4 | `payments/04-cancel-payment.sh`         | `DELETE /payments/{id}`                    | Cancel a payment                                     |
