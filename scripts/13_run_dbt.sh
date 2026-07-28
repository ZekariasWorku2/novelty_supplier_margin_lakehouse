#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
[[ -d "$ROOT_DIR/.venv" ]] || die "Missing .venv. Run make init."
# shellcheck disable=SC1091
source "$ROOT_DIR/.venv/bin/activate"
require_cmd dbt

export SNOWFLAKE_ACCOUNT SNOWFLAKE_USER SNOWFLAKE_ROLE SNOWFLAKE_WAREHOUSE SNOWFLAKE_LAKE_DATABASE SNOWFLAKE_WORK_DATABASE
cd "$ROOT_DIR/dbt"

dbt debug --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
dbt docs generate --profiles-dir .

log "dbt views, tests, and documentation completed"
