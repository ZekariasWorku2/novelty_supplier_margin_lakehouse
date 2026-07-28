#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
require_cmd aws
[[ -n "$S3_BUCKET" ]] || die "S3_BUCKET is empty"

log "Creating S3 bucket: $S3_BUCKET in $AWS_REGION"
if aws_cli s3api head-bucket --bucket "$S3_BUCKET" 2>/dev/null; then
  log "Bucket already exists and is accessible"
else
  if [[ "$AWS_REGION" == "us-east-1" ]]; then
    aws_cli s3api create-bucket --bucket "$S3_BUCKET"
  else
    aws_cli s3api create-bucket --bucket "$S3_BUCKET" --create-bucket-configuration "LocationConstraint=$AWS_REGION"
  fi
fi

aws_cli s3api put-public-access-block --bucket "$S3_BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws_cli s3api put-bucket-encryption --bucket "$S3_BUCKET" --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"},"BucketKeyEnabled":true}]}'
aws_cli s3api put-bucket-versioning --bucket "$S3_BUCKET" --versioning-configuration Status=Enabled

if [[ "${ENABLE_S3_LIFECYCLE:-true}" == "true" ]]; then
  cat > "$ROOT_DIR/build/s3-lifecycle.json" <<JSON
{"Rules":[
  {"ID":"ArchiveRawAfter30Days","Status":"Enabled","Filter":{"Prefix":"landing/"},"Transitions":[{"Days":30,"StorageClass":"STANDARD_IA"},{"Days":90,"StorageClass":"GLACIER_IR"}]},
  {"ID":"AbortMultipartUploads","Status":"Enabled","Filter":{},"AbortIncompleteMultipartUpload":{"DaysAfterInitiation":7}}
]}
JSON
  aws_cli s3api put-bucket-lifecycle-configuration --bucket "$S3_BUCKET" --lifecycle-configuration "file://$ROOT_DIR/build/s3-lifecycle.json"
fi

for prefix in landing/sqlserver landing/supplier_files iceberg/bronze iceberg/silver iceberg/gold logs; do
  aws_cli s3api put-object --bucket "$S3_BUCKET" --key "$prefix/.keep" >/dev/null
 done

log "S3 lake foundation created"
