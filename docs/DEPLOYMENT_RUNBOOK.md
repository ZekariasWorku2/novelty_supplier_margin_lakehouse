# Deployment Runbook

Run every command from the project root.

## Phase 0 — Configure

```bash
cp .env.example .env
nano .env
make prereq
make init
```

Required `.env` values:

- `S3_BUCKET` — globally unique
- `SQLSERVER_HOST`, `SQLSERVER_USER`, `SQLSERVER_PASSWORD`
- `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`
- `SNOWFLAKE_CONNECTION` — existing Snowflake CLI/SnowSQL connection

`AWS_ACCOUNT_ID`, `LOAD_DATE`, and `BATCH_ID` may be left empty and resolved by scripts.

## Phase 1 — AWS foundation

```bash
make aws-foundation
```

This creates:

- Versioned and encrypted S3 bucket
- Raw and Iceberg prefixes
- Lake Formation registration role
- Snowflake Glue catalog role
- Snowflake raw landing read role
- Ingestion and finance analyst roles
- Registered `s3://<bucket>/iceberg` Lake Formation location
- Bronze, Silver, and Gold Glue namespaces
- Pre-table Lake Formation permissions

## Phase 2 — Extract and land source data

```bash
make extract
make upload
```

Review:

```bash
cat data/extracts/<load-date>/source_row_counts.tsv
aws s3 ls s3://<bucket>/landing/ --recursive --profile <profile>
```

## Phase 3 — Render account-specific files

```bash
make render
```

Rendered output is written under `build/aws` and `build/snowflake`.

## Phase 4 — Snowflake integration handshake

```bash
make snowflake-a
```

Snowflake returns four values:

- `GLUE_AWS_IAM_USER_ARN`
- `GLUE_AWS_EXTERNAL_ID`
- `STORAGE_AWS_IAM_USER_ARN`
- `STORAGE_AWS_EXTERNAL_ID`

Enter them into:

```text
config/snowflake_trust_values.env
```

Then run:

```bash
make trust
```

Do not recreate either Snowflake integration after updating trust unless you also repeat the handshake. Recreating an integration changes its external ID.

## Phase 5 — Create and load Iceberg tables

```bash
make snowflake-b
```

This waits for the Glue namespaces to synchronize into Snowflake, then creates:

- Snowflake catalog-linked database
- Snowflake work database and external stage
- Empty Bronze, Silver, and Gold Iceberg tables
- Initial Bronze data load from S3

If the catalog-linked database or writable Glue tables are unavailable for the account, stop and review `docs/KNOWN_LIMITATIONS.md` rather than switching architecture silently.

## Phase 6 — Transform with dbt

```bash
make dbt
```

The dbt project creates transformation views in the Snowflake work database and runs data-quality tests.

## Phase 7 — Publish to Iceberg

```bash
make publish
```

The `publish_all` dbt macro writes the transformation results into the Silver and Gold Iceberg tables in S3.

## Phase 8 — Finalize governance

```bash
make lf-grants
```

This grants:

- Snowflake integration role: all required Iceberg table permissions
- Ingestion role: Bronze access only
- Finance analyst role: Gold read access only

It also applies LF-Tags to each table.

## Phase 9 — Validate

```bash
make validate
```

Review dbt test results, Glue locations, row counts, and business queries.

## Phase 10 — Iceberg correction and time-travel demonstration

```bash
make demo
```

The demo:

1. Captures the current table state.
2. Applies a controlled supplier-cost correction.
3. Rebuilds dbt transformations.
4. Republishes Silver and Gold tables.
5. Provides a timestamp for historical comparison.

## Cleanup

```bash
make cleanup
```

The S3 bucket is retained deliberately. Review it before deleting it manually.
