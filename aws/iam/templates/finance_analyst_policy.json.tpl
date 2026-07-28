{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["glue:GetDatabase", "glue:GetTable", "glue:GetTables"],
      "Resource": [
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:catalog",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:database/gold",
        "arn:aws:glue:{{AWS_REGION}}:{{AWS_ACCOUNT_ID}}:table/gold/*"
      ]
    },
    {"Effect": "Allow", "Action": "lakeformation:GetDataAccess", "Resource": "*"}
  ]
}
