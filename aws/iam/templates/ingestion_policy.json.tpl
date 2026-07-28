{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetBucketLocation", "s3:ListBucket"],
      "Resource": "arn:aws:s3:::{{S3_BUCKET}}"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": [
        "arn:aws:s3:::{{S3_BUCKET}}/landing/*",
        "arn:aws:s3:::{{S3_BUCKET}}/iceberg/bronze/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": ["glue:GetDatabase", "glue:GetTable", "glue:GetTables", "glue:CreateTable", "glue:UpdateTable"],
      "Resource": [
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:catalog",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:database/bronze",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:table/bronze/*"
      ]
    },
    {"Effect": "Allow", "Action": "lakeformation:GetDataAccess", "Resource": "*"}
  ]
}
