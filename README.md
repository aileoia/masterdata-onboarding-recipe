# masterdata-onboarding

> Self-service membership application for new families: staff invite, parents
> fill in a form, and on approval the family is created in Grist.

<!-- metadata -->

- **Category**: Utilities
- **Status**: 1, alpha
- **Image**: [`ghcr.io/aileoia/masterdata-onboarding`](https://github.com/aileoia/masterdata-onboarding/pkgs/container/masterdata-onboarding), 4, upstream
- **Healthcheck**: Yes
- **Backups**: Yes
- **Email**: Yes
- **Tests**: No
- **SSO**: Yes

<!-- endmetadata -->

Staff log in through Authentik at `https://<domain>/admin/` and create one-time
invites. A family opens its link at `https://<domain>/i/<token>` without an
account. The service only reads and creates records in Grist. Applications stay
on the volume `data` until staff decide; after that only the decision and the
keys of the created records are left.

Grist is reached through the gate in front of it, a service named `gate` that
listens on port 8484 in Grist's stack, never directly.

## Before deploying

- Authentik has an OAuth2 provider and application with the slug
  `OIDC_CLIENT_ID`, the redirect address `https://<domain>/admin/callback`, and
  the group names in the claim `groups`. Its client secret is this app's secret
  `oidc_client_secret`.
- Authentik has the flow `default-recovery-flow`, which the welcome mail links
  to: new members set their first password there.
- Grist has a service account that may read and create the master data; its API
  key is this app's secret `grist_api_key`. Only Grist can make the key.
- Grist is deployed on the same server, on the `proxy` network.
- Something creates the Authentik account of each new person in Grist, such as
  [`masterdata-authentik-sync`](https://github.com/aileoia/masterdata-authentik-sync-recipe).

## Quick start

```sh
abra app new github.com/aileoia/masterdata-onboarding-recipe
abra app config <domain>     # AUTHENTIK_DOMAIN, GRIST_DOMAIN, PRIVACY_POLICY_URL, SMTP_*
abra app secret generate <domain> session_secret v1
abra app secret insert <domain> oidc_client_secret v1 <the client secret in Authentik>
abra app secret insert <domain> grist_api_key v1 <the service account's API key>
abra app secret insert <domain> smtp_password v1 <the mail account's password>
abra app deploy <domain>
```

## Commands

- `abra app cmd <domain> app housekeeping`: delete old invites now.
- `abra app cmd <domain> app snapshot`: copy the database in use to
  `/data/snapshot.sqlite3`.

## Backups

[`backup-bot-two`](https://recipes.coopcloud.tech/backup-bot-two) copies the
database with SQLite's online backup, saves the copy, and removes it again. To
restore, stop the app and put the copy back as `/data/onboarding.sqlite3`.

Code and tests: [`aileoia/masterdata-onboarding`](https://github.com/aileoia/masterdata-onboarding).
