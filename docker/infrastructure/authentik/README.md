# Authentik

Single sign-on. One account signs you in to several apps, so you don't need a password for each one.

## How it works

1. You open an app, for example Nextcloud.
2. The app sends your browser to Authentik.
3. You sign in there once. Authentik sends you back with signed proof of who you are (OpenID Connect).
4. The next app sends you to Authentik too, which already knows you, so you go straight in.

Apps connected here: Guacamole, Immich, Nextcloud, Portainer, Stirling PDF and Vaultwarden.

## Containers

| Container | Job |
|-----------|-----|
| `server` | Login pages, admin pages and the sign-in API |
| `worker` | Background jobs |
| `postgresql` | Users, apps and settings |
| `redis` | Sessions and cache |

## Ports

| Port | Purpose |
|------|---------|
| 9001 | HTTP |
| 9444 | HTTPS |

## Setup

1. Create a `.env` file:

   ```bash
   AUTHENTIK_TAG=change-me                  # the newest version
   PG_PASS=change-me                        # openssl rand -hex 32
   AUTHENTIK_SECRET_KEY=change-me           # openssl rand -hex 50
   AUTHENTIK_ERROR_REPORTING__ENABLED=false
   AUTHENTIK_BOOTSTRAP_EMAIL=you@yourdomain.com
   AUTHENTIK_BOOTSTRAP_PASSWORD=change-me   # for the first sign-in
   ```

2. In `compose.yml`, set `AUTHENTIK_HOST` to your own address. Do it in both places.
3. Run `docker compose up -d`. The first start takes a few minutes.
4. In your reverse proxy, send that address to the `server` container, port 9443, over HTTPS, with WebSockets on.
5. Sign in, create your own admin account, turn on two-factor login, and switch the first account off.

## Connect an app

1. In Authentik, go to Applications and create one with an OAuth2/OpenID provider.
2. Enter the redirect address from the app's own documentation.
3. Put the client ID and secret in the app's `.env` file.

Three examples in this repo: [Guacamole](../../remote-access/guacamole/), [Vaultwarden](../../productivity/vaultwarden/)
and [Stirling PDF](../../tools/stirling-pdf/).

## Lessons learned

- Send the proxy to the HTTPS port. Over plain HTTP, Authentik builds `http://` links and browsers block them.
- `AUTHENTIK_LISTEN__TRUSTED_PROXY_CIDRS` should list only the network your proxy is on.
- **Official docs**: https://docs.goauthentik.io/
