#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
# shellcheck disable=SC1091
source "$ROOT_DIR/.venv/bin/activate"
export SNOWFLAKE_ACCOUNT SNOWFLAKE_USER SNOWFLAKE_ROLE SNOWFLAKE_WAREHOUSE SNOWFLAKE_LAKE_DATABASE SNOWFLAKE_WORK_DATABASE
cd "$ROOT_DIR/dbt"
dbt run-operation publish_all --profiles-dir .
log "Silver and Gold Iceberg targets published"
