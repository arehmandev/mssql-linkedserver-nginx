#!/usr/bin/env bash
set -euo pipefail

cd $(dirname $0)/..

SQL_DIR="$(pwd)/sql"
SA_PASS='YourStrong!Passw0rd'

echo "0) Run init job to fix volume ownership"
docker compose run --rm mssql-init

echo "0.1) Start mssql and nginx services"
docker compose up -d mssql1 mssql2 nginx

# Wait for mssql1 to be connectable by polling with sqlcmd
echo "Waiting for mssql1 to accept connections (polling)..."
MAX_WAIT=120  # seconds
INTERVAL=5    # seconds between attempts
ELAPSED=0
while true; do
  if docker run --platform linux/amd64 --rm -i mcr.microsoft.com/mssql-tools:latest \
       /opt/mssql-tools/bin/sqlcmd -S host.docker.internal,1433 -U sa -P "$SA_PASS" -Q "SELECT 1" > /dev/null 2>&1; then
    echo "mssql1 is accepting connections via nginx proxy"
    break
  fi
  if [ "$ELAPSED" -ge "$MAX_WAIT" ]; then
    echo "Timed out waiting for mssql1 after ${MAX_WAIT}s" >&2
    exit 1
  fi
  echo "mssql1 not ready yet; waiting ${INTERVAL}s... (elapsed ${ELAPSED}s)"
  sleep "$INTERVAL"
  ELAPSED=$((ELAPSED + INTERVAL))
done

echo "1) Run linked-server creation (test_linked_server.sql) against mssql1 (proxy: localhost:1433)"
docker run --platform linux/amd64 --rm -i -v "$SQL_DIR:/work" mcr.microsoft.com/mssql-tools:latest \
  /opt/mssql-tools/bin/sqlcmd -S host.docker.internal,1433 -U sa -P "$SA_PASS" -i /work/test_linked_server.sql

echo "\n2) Enable RPC / data access on the linked server (enable_rpc_on_linked_server.sql)"
docker run --platform linux/amd64 --rm -i -v "$SQL_DIR:/work" mcr.microsoft.com/mssql-tools:latest \
  /opt/mssql-tools/bin/sqlcmd -S host.docker.internal,1433 -U sa -P "$SA_PASS" -i /work/enable_rpc_on_linked_server.sql

echo "\n3) Create remote DB/table and insert row via linked server (create_and_list_remote_table.sql)"
docker run --platform linux/amd64 --rm -i -v "$SQL_DIR:/work" mcr.microsoft.com/mssql-tools:latest \
  /opt/mssql-tools/bin/sqlcmd -S host.docker.internal,1433 -U sa -P "$SA_PASS" -i /work/create_and_list_remote_table.sql

echo "\n4) List databases on mssql2 (direct to host:14332)"
docker run --platform linux/amd64 --rm -i -v "$SQL_DIR:/work" mcr.microsoft.com/mssql-tools:latest \
  /opt/mssql-tools/bin/sqlcmd -S host.docker.internal,14332 -U sa -P "$SA_PASS" -Q "SELECT name FROM sys.databases;"

echo "\nDone."
