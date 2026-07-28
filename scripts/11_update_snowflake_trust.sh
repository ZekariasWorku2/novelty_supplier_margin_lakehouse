#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
TRUST_FILE="$ROOT_DIR/config/snowflake_trust_values.env"
[[ -f "$TRUST_FILE" ]] || die "Missing $TRUST_FILE"
set -a
# shellcheck disable=SC1090
source "$TRUST_FILE"
set +a

for var in GLUE_AWS_IAM_USER_ARN GLUE_AWS_EXTERNAL_ID STORAGE_AWS_IAM_USER_ARN STORAGE_AWS_EXTERNAL_ID; do
  [[ -n "${!var:-}" ]] || die "$var is empty in $TRUST_FILE"
 done

jq -n --arg principal "$GLUE_AWS_IAM_USER_ARN" --arg external "$GLUE_AWS_EXTERNAL_ID" \
'{Version:"2012-10-17",Statement:[{Effect:"Allow",Principal:{AWS:$principal},Action:"sts:AssumeRole",Condition:{StringEquals:{"sts:ExternalId":$external}}}]}' \
> "$ROOT_DIR/build/snowflake_catalog_trust_final.json"

jq -n --arg principal "$STORAGE_AWS_IAM_USER_ARN" --arg external "$STORAGE_AWS_EXTERNAL_ID" \
'{Version:"2012-10-17",Statement:[{Effect:"Allow",Principal:{AWS:$principal},Action:"sts:AssumeRole",Condition:{StringEquals:{"sts:ExternalId":$external}}}]}' \
> "$ROOT_DIR/build/snowflake_landing_trust_final.json"

aws_cli iam update-assume-role-policy --role-name "$SNOWFLAKE_CATALOG_ROLE" --policy-document "file://$ROOT_DIR/build/snowflake_catalog_trust_final.json"
aws_cli iam update-assume-role-policy --role-name "$SNOWFLAKE_LANDING_ROLE" --policy-document "file://$ROOT_DIR/build/snowflake_landing_trust_final.json"

log "AWS trust policies updated for Snowflake"
