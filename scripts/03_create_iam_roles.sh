#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
require_cmd jq
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

create_or_update_role() {
  local name="$1" trust="$2" policy="$3"
  if aws_cli iam get-role --role-name "$name" >/dev/null 2>&1; then
    log "Role exists: $name"
    aws_cli iam update-assume-role-policy --role-name "$name" --policy-document "file://$trust"
  else
    aws_cli iam create-role --role-name "$name" --assume-role-policy-document "file://$trust" >/dev/null
  fi
  aws_cli iam put-role-policy --role-name "$name" --policy-name "${name}InlinePolicy" --policy-document "file://$policy"
}

log "Creating Lake Formation registration role"
create_or_update_role "$LF_REGISTRATION_ROLE" \
  "$ROOT_DIR/build/aws/lf_registration_trust.json" \
  "$ROOT_DIR/build/aws/lf_registration_policy.json"

log "Creating Snowflake catalog role with bootstrap trust"
create_or_update_role "$SNOWFLAKE_CATALOG_ROLE" \
  "$ROOT_DIR/build/aws/bootstrap_trust.json" \
  "$ROOT_DIR/build/aws/snowflake_catalog_policy.json"

log "Creating Snowflake landing-stage role with bootstrap trust"
create_or_update_role "$SNOWFLAKE_LANDING_ROLE" \
  "$ROOT_DIR/build/aws/bootstrap_trust.json" \
  "$ROOT_DIR/build/aws/snowflake_landing_policy.json"

log "Creating ingestion role"
create_or_update_role "$INGESTION_ROLE" \
  "$ROOT_DIR/build/aws/bootstrap_trust.json" \
  "$ROOT_DIR/build/aws/ingestion_policy.json"

log "Creating finance analyst role"
create_or_update_role "$FINANCE_ANALYST_ROLE" \
  "$ROOT_DIR/build/aws/bootstrap_trust.json" \
  "$ROOT_DIR/build/aws/finance_analyst_policy.json"

log "IAM roles created. Bootstrap trust will be replaced after Snowflake phase A."
