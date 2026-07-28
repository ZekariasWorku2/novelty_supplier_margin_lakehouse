#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
require_cmd jq

CALLER_ARN="$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Arn --output text)"
REG_ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${LF_REGISTRATION_ROLE}"
RESOURCE_ARN="arn:aws:s3:::${S3_BUCKET}/iceberg"

log "Preserving current Lake Formation settings and adding caller as data lake admin"
CURRENT="$ROOT_DIR/build/current-lf-settings.json"
aws_cli lakeformation get-data-lake-settings > "$CURRENT"
jq --arg arn "$CALLER_ARN" '
  .DataLakeSettings.DataLakeAdmins = ((.DataLakeSettings.DataLakeAdmins // []) + [{"DataLakePrincipalIdentifier":$arn}] | unique_by(.DataLakePrincipalIdentifier))
  | .DataLakeSettings
' "$CURRENT" > "$ROOT_DIR/build/merged-lf-settings.json"
aws_cli lakeformation put-data-lake-settings --data-lake-settings "file://$ROOT_DIR/build/merged-lf-settings.json"

log "Registering Iceberg S3 prefix with Lake Formation"
if aws_cli lakeformation list-resources --query "ResourceInfoList[?ResourceArn=='$RESOURCE_ARN'].ResourceArn" --output text | grep -q "$RESOURCE_ARN"; then
  log "Location already registered"
else
  aws_cli lakeformation register-resource --resource-arn "$RESOURCE_ARN" --role-arn "$REG_ROLE_ARN" --with-federation
fi

log "Creating LF-Tags"
for spec in "data_zone:bronze,silver,gold" "business_domain:finance" "classification:internal,confidential"; do
  key="${spec%%:*}"; values="${spec#*:}"
  IFS=',' read -r -a arr <<< "$values"
  json_values="$(printf '%s\n' "${arr[@]}" | jq -R . | jq -s .)"
  if aws_cli lakeformation get-lf-tag --tag-key "$key" >/dev/null 2>&1; then
    aws_cli lakeformation update-lf-tag --tag-key "$key" --tag-values-to-add "$json_values" >/dev/null || true
  else
    aws_cli lakeformation create-lf-tag --tag-key "$key" --tag-values "$json_values"
  fi
 done

log "Lake Formation base configuration complete"
