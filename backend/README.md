# SmartSpend auth API

Tiny Express API that holds the Postgres (Neon) credentials so the Flutter app
never sees them directly. It only handles account signup/login — everything else
(transactions, wallets, budgets, ...) stays local on the device, unchanged.

## Endpoints
- `GET /health` — 200 if the server is up.
- `POST /api/auth/signup` — `{ email, password, firstName, lastName, phone?, currencyCode? }` → `{ token, user }`.
- `POST /api/auth/login` — `{ email, password }` → `{ token, user }`.

## Run locally
```bash
npm install
npm run migrate   # creates the users table on first run
npm start          # listens on 0.0.0.0:4000 by default
```

`.env` (git-ignored) holds `DATABASE_URL` and `JWT_SECRET` — never commit it.

## Running for real testing today
This is started on a developer's machine and reached over the local WiFi network
(the Flutter app points at that machine's LAN IP — see
`AppConfig.authApiBaseUrl`). That only works while the machine is running the
server and both devices share the same network.

## Deploying for real use later
For anything beyond local testing, deploy this to a host that gives you a public
HTTPS URL — e.g. Render, Railway, or Fly.io all have simple free tiers for a small
Node service like this. After deploying:
1. Set `DATABASE_URL` and `JWT_SECRET` as environment variables on the host (not
   in a committed file).
2. Update `AppConfig.authApiBaseUrl` in the Flutter app to the new HTTPS URL.
3. Rotate the Neon database password if it was ever shared/pasted anywhere before
   this point.
