#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/snowflake.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

confirm "Run a controlled 2% supplier-cost correction in Bronze?"
run_snowflake_file "$ROOT_DIR/build/snowflake/05_iceberg_demo.sql" | tee "$ROOT_DIR/logs/iceberg_demo.log"

log "Rebuilding dbt views and republishing downstream Iceberg tables"
"$ROOT_DIR/scripts/13_run_dbt.sh"
"$ROOT_DIR/scripts/14_publish_iceberg.sh"

cat <<MSG
The correction and downstream refresh are complete.

Use the BEFORE_CHANGE_TIMESTAMP printed in logs/iceberg_demo.log for a time-travel comparison in Snowsight:

SELECT *
FROM ${SNOWFLAKE_LAKE_DATABASE}.bronze.supplier_price_lists
AT(TIMESTAMP => '<timestamp>'::TIMESTAMP_LTZ);

Then compare it with the current table state.
MSG
