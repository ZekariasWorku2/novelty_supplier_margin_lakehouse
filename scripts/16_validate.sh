#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/snowflake.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

log "Validating Glue catalog tables"
for zone in bronze silver gold; do
  echo "--- $zone ---"
  aws_cli glue get-tables --database-name "$zone" --query 'TableList[].{Name:Name,Type:TableType,Location:StorageDescriptor.Location}' --output table
 done

log "Running dbt tests"
# shellcheck disable=SC1091
source "$ROOT_DIR/.venv/bin/activate"
export SNOWFLAKE_ACCOUNT SNOWFLAKE_USER SNOWFLAKE_ROLE SNOWFLAKE_WAREHOUSE SNOWFLAKE_LAKE_DATABASE SNOWFLAKE_WORK_DATABASE
(cd "$ROOT_DIR/dbt" && dbt test --profiles-dir .)

log "Running Snowflake business and row-count validation"
run_snowflake_file "$ROOT_DIR/build/snowflake/04_validate_platform.sql"

log "Validation complete"
