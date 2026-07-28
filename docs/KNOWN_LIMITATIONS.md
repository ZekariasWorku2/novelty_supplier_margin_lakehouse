# Known Limitations and Deliberate Pilot Choices

1. **Writable external Iceberg support is relatively new.** The project depends on Snowflake writable externally managed Iceberg tables and a Glue REST catalog-linked database. Availability can vary by Snowflake account, edition, region, and rollout status.

2. **Catalog-linked Iceberg tables using vended credentials do not support CTAS in this deployment path.** Empty Iceberg tables are created explicitly, followed by inserts. dbt models are views in a work database and are published by a dbt macro.

3. **Raw landing access uses a separate Snowflake S3 storage integration.** Lake Formation governs the Iceberg zones. The raw landing prefix is protected through a read-only IAM role because arbitrary raw files are not Data Catalog tables eligible for the same catalog-vended credential path.

4. **dbt publication defaults to full replacement.** The starter macro truncates and reloads Silver and Gold targets for clarity. The Iceberg demo covers DML and corrections. A later production iteration can replace selected targets with key-based `MERGE` statements.

5. **Source extraction is tab-delimited.** This avoids typical CSV comma-escaping problems with `sqlcmd`. The supplier feed remains CSV to demonstrate multi-format ingestion.

6. **Product category is simplified.** WideWorldImporters products can belong to multiple stock groups. The pilot selects the lowest stock-group ID as a primary analytical category.

7. **Supplier cost is estimated.** Purchase-order expected price per outer is divided by quantity per outer. The generated supplier price-list file acts as a higher-priority cost override.

8. **Gross margin excludes some costs.** Freight, duty, warehousing, rebates, and other landed-cost components are out of scope unless added later.

9. **No orchestration service is deployed.** The Mac terminal is the pilot orchestrator, matching the assignment scope.
