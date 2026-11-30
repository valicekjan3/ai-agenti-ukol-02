#!/bin/bash
# Role jen pro čtení, kterou používá AI agent v n8n (agent nesmí měnit data).
set -euo pipefail
psql -v ON_ERROR_STOP=1 -v pw="$AGENT_RO_PASSWORD" --username "$POSTGRES_USER" --dbname dilna <<'SQL'
CREATE ROLE agent_ro LOGIN PASSWORD :'pw';
GRANT CONNECT ON DATABASE dilna TO agent_ro;
GRANT USAGE ON SCHEMA public TO agent_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO agent_ro;
ALTER ROLE agent_ro SET default_transaction_read_only = on;
ALTER ROLE agent_ro SET statement_timeout = '5s';
SQL
