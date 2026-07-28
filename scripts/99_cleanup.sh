#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
source "$(dirname "$0")/lib/snowflake.sh"
load_env
python3 "$ROOT_DIR/scripts/render_templates.py" >/dev/null

confirm "This removes the project Snowflake objects, Glue databases, Lake Formation registration, and IAM roles. Continue?"

log "Cleaning Snowflake objects"
run_snowflake_file "$ROOT_DIR/build/snowflake/99_cleanup.sql" || warn "Snowflake cleanup had errors; continue manually if needed."

log "Deregistering Lake Formation location"
aws_cli lakeformation deregister-resource --resource-arn "arn:aws:s3:::${S3_BUCKET}/iceberg" >/dev/null 2>&1 || true

log "Deleting Glue databases (tables should already be dropped by Snowflake)"
for zone in bronze silver gold; do
  tables="$(aws_cli glue get-tables --database-name "$zone" --query 'TableList[].Name' --output text 2>/dev/null || true)"
  for table in $tables; do aws_cli glue delete-table --database-name "$zone" --name "$table" || true; done
  aws_cli glue delete-database --name "$zone" >/dev/null 2>&1 || true
 done

log "Deleting IAM roles"
for role in "$LF_REGISTRATION_ROLE" "$SNOWFLAKE_CATALOG_ROLE" "$SNOWFLAKE_LANDING_ROLE" "$INGESTION_ROLE" "$FINANCE_ANALYST_ROLE"; do
  aws_cli iam delete-role-policy --role-name "$role" --policy-name "${role}InlinePolicy" >/dev/null 2>&1 || true
  aws_cli iam delete-role --role-name "$role" >/dev/null 2>&1 || true
 done

warn "The S3 bucket was intentionally retained. Delete it only after reviewing Iceberg and raw data: s3://$S3_BUCKET"
