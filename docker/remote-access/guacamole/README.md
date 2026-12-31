# Apache Guacamole

Remote desktop in a browser. It opens RDP, VNC and SSH sessions to machines on the home network, and the computer
you connect from needs nothing installed.

## Containers

| Container | Job |
|-----------|-----|
| `guacd` | Speaks RDP, VNC and SSH to the machines |
| `postgres` | Users, connections and session history |
| `guacamole` | The web page |

They share a private Docker network. Only the web page also joins `npm_default`, so the reverse proxy can reach it.
No port is published on the host.

```
browser → Cloudflare Tunnel → Nginx Proxy Manager → guacamole → guacd → the machine you picked
```

## Sign-in

People sign in through [Authentik](../../infrastructure/authentik/) with OpenID Connect. Guacamole only supports the
implicit flow, so choose that in Authentik. It recognises people by email address and creates an account on their
first visit. New accounts see no machines until an admin shares some with them.

## Setup

1. Copy `.env.example` to `.env` and set `GUAC_DB_PASSWORD`.
2. Create the database schema. PostgreSQL loads it on its first start:

   ```bash
   docker run --rm guacamole/guacamole:latest \
     /opt/guacamole/bin/initdb.sh --postgresql \
     > /mnt/nas/docker-configs/guacamole/init/01-schema.sql
   ```

3. Put your own addresses in the `OPENID_...` lines of `compose.yml`.
4. Run `docker compose up -d` and wait about 30 seconds.
5. The schema comes with a starter admin account whose password is in the Guacamole manual. Make your own admin
   account and delete the starter one **before** the page can be reached from outside.

## Proxy settings

- Forward `http` to `guacamole-web`, port `8080`.
- Turn **WebSockets on**. Without them, sessions drop after a few seconds.
- Force HTTPS.

## Add a machine

Settings → Connections → New Connection. For a Windows machine:

- Protocol RDP, port 3389, and the machine's address. Give it a fixed one in your router first.
- Tick "Ignore server certificate" if the machine uses its own self-signed one.
- Set the resize method to `display-update`, so the desktop follows the size of the browser window.

## Where the data is

| Place | Contents |
|-------|----------|
| Docker volume `guacamole-pgdata` | The database |
| `/mnt/nas/docker-configs/guacamole/init` | The schema file, read-only |

The database is in a Docker volume and not on the NAS for a reason. PostgreSQL changes the owner of its folder when it
starts. That fails on an NFS share, and the container then restarts forever.

## Troubleshooting

- **404 instead of the login page:** open `/guacamole/`, not `/`.
- **Sessions drop after a few seconds:** WebSockets are off in the proxy.
- **"User account does not exist" on a new setup:** the schema didn't load. It only loads into an empty database, so
  check that `01-schema.sql` was in place before the first start.
- **Slow first page:** normal. It is quick after that.

**Official docs**: https://guacamole.apache.org/doc/gug/
