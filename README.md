# Card fraud detection service (Rust)

Scores each transaction in real time and returns APPROVE, REVIEW or DECLINE with reasons.

## Run
    export FRAUD_API_KEY=$(openssl rand -hex 32)
    cargo run --release          # listens on 127.0.0.1:8080
    cargo test

## Try it
    curl -s localhost:8080/v1/transactions \
      -H "Authorization: Bearer $FRAUD_API_KEY" -H 'content-type: application/json' \
      -d '{"transaction_id":"t1","card_token":"tok_123","amount":7500000,"currency":"INR",
           "merchant_id":"m-42","mcc":"5732","country":"IN","card_present":false}'

## Endpoints
| Method | Path | Auth |
|---|---|---|
| POST | /v1/transactions | Bearer key |
| GET | /v1/decisions/{id} | Bearer key |
| GET | /metrics | Bearer key |
| GET | /health | none |

## Layout
- `src/rules.rs`: fraud rules (add new ones here, plus a score in the config)
- `src/engine.rs`: scoring, idempotency, card profiles
- `src/api.rs`: HTTP, auth, audit logging
- `config/default.toml`: thresholds and lists (example values, restart to apply)

## Before production
This is a starting foundation, not a finished production system.
- State is in memory: it is lost on restart and not shared between instances.
  Move profiles and idempotency records to Redis or a database.
- Send audit logs to durable, access-controlled storage.
- Terminate TLS in front of the service; add rate limiting and per-client keys.
- Tune rules on labelled data. There is no machine-learning model.
- Get a PCI DSS scope and compliance review.
