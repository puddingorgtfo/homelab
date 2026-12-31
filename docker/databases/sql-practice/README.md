# SQL practice database

Microsoft SQL Server 2022 in a container, with [Adminer](https://www.adminer.org/) as a web page for it. A safe place
to practise SQL on a real server and start over whenever you like.

## What is custom here

SQL Server's image has no built-in way to load a database on first start, so [entrypoint.sh](entrypoint.sh) does it:

1. It starts SQL Server and waits until it answers.
2. If the practice database isn't there yet, it runs `init/01_schema.sql` and then `init/02_seed.sql`.
3. If the database exists, it skips that step, so your work survives a restart.

## Setup

1. Add your own `init/01_schema.sql` and `init/02_seed.sql`. The schema has to create the database that
   `entrypoint.sh` looks for.
2. Put `SA_PASSWORD=change-me` in a `.env` file. SQL Server wants at least 8 characters, with a mix of capitals, small
   letters, digits and symbols.
3. Run `docker compose up -d`.
4. Open port 8097 for Adminer. Choose MS SQL, server `sqlserver`, user `sa`.

## Ports

| Port | Purpose |
|------|---------|
| 1433 | SQL Server, for tools such as DBeaver or Azure Data Studio |
| 8097 | Adminer |

To start over, run `docker compose down -v`. That deletes the practice database, and the next start builds it again.
