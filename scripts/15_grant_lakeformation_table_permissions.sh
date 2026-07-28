#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env

SNOWFLAKE_PRINCIPAL="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${SNOWFLAKE_CATALOG_ROLE}"
INGESTION_PRINCIPAL="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${INGESTION_ROLE}"
FINANCE_PRINCIPAL="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${FINANCE_ANALYST_ROLE}"

grant_table_wildcard() {
  local principal="$1" database="$2" permissions="$3"
  aws_cli lakeformation grant-permissions \
    --principal "{\"DataLakePrincipalIdentifier\":\"$principal\"}" \
    --resource "{\"Table\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"DatabaseName\":\"$database\",\"TableWildcard\":{}}}" \
    --permissions $permissions >/dev/null || true
}

log "Granting Snowflake role permissions on all Iceberg zones"
for zone in bronze silver gold; do
  grant_table_wildcard "$SNOWFLAKE_PRINCIPAL" "$zone" "ALL"
 done

log "Granting ingestion role Bronze data permissions"
grant_table_wildcard "$INGESTION_PRINCIPAL" bronze "SELECT INSERT DELETE DESCRIBE"

log "Granting finance analyst Gold read permissions"
aws_cli lakeformation grant-permissions \
  --principal "{\"DataLakePrincipalIdentifier\":\"$FINANCE_PRINCIPAL\"}" \
  --resource "{\"Database\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"Name\":\"gold\"}}" \
  --permissions DESCRIBE >/dev/null || true
grant_table_wildcard "$FINANCE_PRINCIPAL" gold "SELECT DESCRIBE"

log "Applying LF-Tags to individual tables"
for zone in bronze silver gold; do
  tables="$(aws_cli glue get-tables --database-name "$zone" --query 'TableList[].Name' --output text)"
  for table in $tables; do
    classification="internal"
    [[ "$zone" == "gold" ]] && classification="confidential"
    aws_cli lakeformation add-lf-tags-to-resource \
      --resource "{\"Table\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"DatabaseName\":\"$zone\",\"Name\":\"$table\"}}" \
      --lf-tags "[{\"TagKey\":\"data_zone\",\"TagValues\":[\"$zone\"]},{\"TagKey\":\"business_domain\",\"TagValues\":[\"finance\"]},{\"TagKey\":\"classification\",\"TagValues\":[\"$classification\"]}]" >/dev/null || true
  done
 done

log "Lake Formation table grants and tags complete"
