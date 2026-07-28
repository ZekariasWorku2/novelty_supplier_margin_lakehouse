{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "GlueIcebergCatalogReadWrite",
      "Effect": "Allow",
      "Action": [
        "glue:GetCatalog", "glue:GetDatabase", "glue:GetDatabases",
        "glue:CreateDatabase", "glue:UpdateDatabase", "glue:DeleteDatabase",
        "glue:GetTable", "glue:GetTables", "glue:CreateTable",
        "glue:UpdateTable", "glue:DeleteTable"
      ],
      "Resource": [
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:catalog",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:database/bronze",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:database/silver",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:database/gold",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:table/bronze/*",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:table/silver/*",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:table/gold/*"
      ]
    },
    {
      "Sid": "LakeFormationCredentialVending",
      "Effect": "Allow",
      "Action": "lakeformation:GetDataAccess",
      "Resource": "*"
    },
    {
      "Sid": "IcebergPrefixSupport",
      "Effect": "Allow",
      "Action": ["s3:ListBucket", "s3:GetBucketLocation"],
      "Resource": "arn:aws:s3:::{{S3_BUCKET}}",
      "Condition": {"StringLike": {"s3:prefix": ["iceberg/*"]}}
    },
    {
      "Sid": "IcebergObjectReadWrite",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::{{S3_BUCKET}}/iceberg/*"
    }
  ]
}
