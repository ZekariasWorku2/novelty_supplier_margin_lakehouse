# First Deployment Checklist

1. Copy `.env.example` to `.env`.
2. Set the AWS profile, region, unique S3 bucket, SQL Server connection, and Snowflake connection values.
3. Run `make prereq` and `make init`.
4. Run `make aws-foundation`.
5. Run `make extract` and review source row counts.
6. Run `make upload` and verify the landing prefixes in S3.
7. Run `make snowflake-a`, copy the four trust values, and run `make trust`.
8. Run `make snowflake-b`; the script waits for Glue namespace synchronization before creating Iceberg tables.
9. Run `make dbt`, `make publish`, and `make lf-grants`.
10. Run `make validate`, then `make demo` when ready to demonstrate an Iceberg correction and historical comparison.

Stop at the first error. Do not skip a failed phase, because later phases depend on its resources and permissions.
