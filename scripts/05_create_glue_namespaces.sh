#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env

for zone in bronze silver gold; do
  location="s3://${S3_BUCKET}/iceberg/${zone}/"
  if aws_cli glue get-database --name "$zone" >/dev/null 2>&1; then
    log "Glue database exists: $zone"
  else
    aws_cli glue create-database --database-input "{\"Name\":\"$zone\",\"Description\":\"Novelty margin ${zone} Iceberg namespace\",\"LocationUri\":\"$location\"}"
  fi
  aws_cli lakeformation add-lf-tags-to-resource \
    --resource "{\"Database\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"Name\":\"$zone\"}}" \
    --lf-tags "[{\"TagKey\":\"data_zone\",\"TagValues\":[\"$zone\"]},{\"TagKey\":\"business_domain\",\"TagValues\":[\"finance\"]}]" >/dev/null || true
 done

log "Glue namespaces created"

SNOWFLAKE_PRINCIPAL="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${SNOWFLAKE_CATALOG_ROLE}"
INGESTION_PRINCIPAL="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${INGESTION_ROLE}"
DATA_LOCATION="arn:aws:s3:::${S3_BUCKET}/iceberg"

log "Granting pre-table Lake Formation permissions required for Iceberg table creation"
aws_cli lakeformation grant-permissions \
  --principal "{\"DataLakePrincipalIdentifier\":\"$SNOWFLAKE_PRINCIPAL\"}" \
  --resource "{\"DataLocation\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"ResourceArn\":\"$DATA_LOCATION\"}}" \
  --permissions DATA_LOCATION_ACCESS >/dev/null || true

for zone in bronze silver gold; do
  aws_cli lakeformation grant-permissions \
    --principal "{\"DataLakePrincipalIdentifier\":\"$SNOWFLAKE_PRINCIPAL\"}" \
    --resource "{\"Database\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"Name\":\"$zone\"}}" \
    --permissions ALL >/dev/null || true
 done

aws_cli lakeformation grant-permissions \
  --principal "{\"DataLakePrincipalIdentifier\":\"$INGESTION_PRINCIPAL\"}" \
  --resource "{\"Database\":{\"CatalogId\":\"$AWS_ACCOUNT_ID\",\"Name\":\"bronze\"}}" \
  --permissions DESCRIBE CREATE_TABLE >/dev/null || true
