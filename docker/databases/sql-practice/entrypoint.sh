#!/bin/bash

/opt/mssql/bin/sqlservr &
MSSQL_PID=$!

echo "[init] Waiting for SQL Server to be ready..."
for i in $(seq 1 40); do
    if /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -Q "SELECT 1" -C > /dev/null 2>&1; then
        echo "[init] SQL Server is up after ${i} attempt(s)."

        DB_EXISTS=$(/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" \
            -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.databases WHERE name='PracticeDB'" \
            -h -1 -W -C 2>/dev/null | tr -d ' \r\n')

        if [ "$DB_EXISTS" = "0" ]; then
            echo "[init] Creating database and schema..."
            /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" \
                -i /init/01_schema.sql -C

            echo "[init] Seeding data..."
            /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" \
                -d PracticeDB -i /init/02_seed.sql -C

            echo "[init] Done. PracticeDB database is ready."
        else
            echo "[init] Database already exists — skipping init."
        fi
        break
    fi
    echo "[init] Attempt $i/40, retrying in 3s..."
    sleep 3
done

wait $MSSQL_PID
