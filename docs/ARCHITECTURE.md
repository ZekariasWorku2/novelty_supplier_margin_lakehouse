# Architecture

```text
Sources
  - WideWorldImporters SQL Server
  - Supplier price-list CSV
        |
        v
Amazon S3 raw landing zone
        |
        v
Bronze Iceberg tables in S3
        |
        |  AWS Glue catalog + Lake Formation authorization
        v
Snowflake compute executes dbt Silver SQL views
        |
        v
Silver Iceberg tables in S3
        |
        v
Snowflake compute executes dbt Gold SQL views
        |
        v
Gold Iceberg marts in S3
        |
        v
Snowsight / SQL analytics
```

## Component responsibilities

| Component | Responsibility |
|---|---|
| S3 | Physical storage for raw files, Parquet data, Iceberg metadata |
| Apache Iceberg | Transactions, snapshots, schema evolution, partition abstraction |
| Glue Data Catalog | Iceberg namespaces and table metadata |
| Lake Formation | AWS-side database, table, location, and credential-vending governance |
| Snowflake | SQL compute, external-stage loading, DML, analytical querying |
| dbt | Transformation definitions, tests, documentation, lineage, publication macro |


## Region note

The diagram label is illustrative. The deployed AWS Region is controlled by `AWS_REGION` in `.env`; keep it aligned with your existing SQL Server and Snowflake connectivity requirements.
