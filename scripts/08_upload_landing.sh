#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env

EXTRACT_DIR="$ROOT_DIR/data/extracts/$LOAD_DATE/sqlserver"
[[ -d "$EXTRACT_DIR" ]] || die "Missing $EXTRACT_DIR. Run make extract."

log "Uploading SQL Server extracts"
for file in "$EXTRACT_DIR"/*.tsv; do
  name="$(basename "$file" .tsv)"
  aws s3 cp "$file" "s3://$S3_BUCKET/landing/sqlserver/$name/load_date=$LOAD_DATE/$(basename "$file")" \
    --profile "$AWS_PROFILE" --region "$AWS_REGION" --sse AES256
 done

supplier_file="$ROOT_DIR/data/supplier_files/generated_supplier_price_list_${LOAD_DATE}.csv"
[[ -f "$supplier_file" ]] || die "Missing generated supplier file: $supplier_file"
aws s3 cp "$supplier_file" "s3://$S3_BUCKET/landing/supplier_files/price_lists/load_date=$LOAD_DATE/$(basename "$supplier_file")" \
  --profile "$AWS_PROFILE" --region "$AWS_REGION" --sse AES256

aws s3 cp "$ROOT_DIR/data/extracts/$LOAD_DATE/source_row_counts.tsv" \
  "s3://$S3_BUCKET/logs/source_row_counts/load_date=$LOAD_DATE/source_row_counts.tsv" \
  --profile "$AWS_PROFILE" --region "$AWS_REGION" --sse AES256

log "Landing upload complete"
