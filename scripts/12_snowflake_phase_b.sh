#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/snowflake.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

log "Creating Snowflake catalog-linked database and landing stage"
run_snowflake_file "$ROOT_DIR/build/snowflake/01_phase_b_platform.sql"

# The Glue namespaces already exist, but a catalog-linked database discovers them asynchronously.
# Wait slightly longer than the configured 60-second sync interval before issuing DDL in those schemas.
log "Waiting for catalog-linked database to discover bronze, silver, and gold namespaces"
sleep "${CATALOG_SYNC_WAIT_SECONDS:-70}"

log "Creating Bronze, Silver, and Gold Iceberg tables"
run_snowflake_file "$ROOT_DIR/build/snowflake/02_create_iceberg_tables.sql"

log "Applying Snowflake role grants"
run_snowflake_file "$ROOT_DIR/build/snowflake/06_grant_snowflake_roles.sql"

log "Loading Bronze Iceberg tables from S3 landing data"
run_snowflake_file "$ROOT_DIR/build/snowflake/03_load_bronze.sql"

log "Snowflake phase B complete"
