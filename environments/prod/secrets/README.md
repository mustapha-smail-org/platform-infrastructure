# prod/secrets/ — resolved secret material (NOT in git)

Everything here is git-ignored. It is placed on the VPS at deploy time (by CI
over SSH, or by hand for the first bring-up) with strict perms:

    chmod 700 environments/prod/secrets
    chmod 600 environments/prod/secrets/*

Expected files (mounted into containers by `docker-compose.yml`):

| File                              | Mounted at                     | Used by         |
|-----------------------------------|--------------------------------|-----------------|
| `application-catalog-service.yaml`| `/etc/secrets/application.yaml` | catalog-service |
| `application-data-ingestion.yaml` | `/etc/secrets/application.yaml` | data-ingestion  |
| `kafka-ca.pem`                    | `/etc/secrets/ca.pem`           | catalog, ingest |
| `admin-frontend.env`              | env vars (`env_file`)           | admin-frontend  |

The `application-*.yaml` files are the `config/application-production.yaml`
from each `*-cd` repo with every `%%SECRET:NAME%%` placeholder already
substituted — the same resolution the CD pipeline did before pushing to Render,
now writing here instead. The frontend needs no file here: it is configured by
env vars in `../.env` (`FRONTEND_API_BASE_URL`, `FRONTEND_SITE_URL`).

The api-gateway needs no file here: it is driven entirely by env vars in
`../.env` (`CATALOG_URI`, `ALLOWED_ORIGINS`, `RATE_LIMIT_BACKEND`).

`admin-frontend.env` is written by hand (prod only). Wrap values in single
quotes so Compose keeps `$` literally; `ADMIN_DB_CA` is a double-quoted
multi-line PEM.

    ADMIN_USERNAME='...'
    ADMIN_PASSWORD_HASH='scrypt:...'     # admin-frontend: scripts/hash-password.mjs
    ADMIN_TOTP_SECRET='...'              # admin-frontend: scripts/new-totp-secret.mjs
    SESSION_SECRET='...'                 # openssl rand -hex 32
    SESSION_GENERATION='1'               # bump to log out every session
    ADMIN_DB_URL='postgresql://paname_admin@<host>:<port>/<db>'
    ADMIN_DB_PASSWORD='...'
    ADMIN_DB_CA="-----BEGIN CERTIFICATE-----
    ...
    -----END CERTIFICATE-----"
    GA_PROPERTY_ID='...'
    GA_SA_CREDENTIALS='{"type":"service_account",...}'   # one line
    TELEGRAM_BOT_TOKEN='...'
    TELEGRAM_CHAT_ID='...'

`PUBLIC_SITE_URL`, `GSC_SITE_URL` and `GATEWAY_METRICS_URL` are set in
`docker-compose.yml`.
