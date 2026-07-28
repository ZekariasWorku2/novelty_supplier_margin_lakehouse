#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/snowflake.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

log "Creating Snowflake catalog and landing integrations"
run_snowflake_file "$ROOT_DIR/build/snowflake/00_phase_a_integrations.sql"

log "Retrieving Snowflake-generated AWS trust values"
run_snowflake_file "$ROOT_DIR/build/snowflake/00_phase_a_describe.sql" | tee "$ROOT_DIR/logs/snowflake_phase_a_describe.log"

if [[ ! -f "$ROOT_DIR/config/snowflake_trust_values.env" ]]; then
  cp "$ROOT_DIR/config/snowflake_trust_values.env.example" "$ROOT_DIR/config/snowflake_trust_values.env"
fi

cat <<MSG

Snowflake phase A is complete.

Open:
  $ROOT_DIR/logs/snowflake_phase_a_describe.log

Copy these values into:
  $ROOT_DIR/config/snowflake_trust_values.env

Catalog integration:
  GLUE_AWS_IAM_USER_ARN
  GLUE_AWS_EXTERNAL_ID

Storage integration:
  STORAGE_AWS_IAM_USER_ARN
  STORAGE_AWS_EXTERNAL_ID

Then run: make trust
MSG
