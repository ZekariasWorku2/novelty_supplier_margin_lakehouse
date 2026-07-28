# Manager Assignment and Scope of Work

## Project

**Supplier Cost and Gross Margin Analytics Lakehouse**

## Business sponsor

Finance and Merchandising

## Assignment

Design and implement a batch-oriented lakehouse that combines product sales with historical supplier costs and produces governed analytical marts for gross-margin and supplier-cost analysis.

The solution must use:

- Amazon S3 as the central data lake
- Apache Iceberg as the open table format
- AWS Glue Data Catalog as the Iceberg catalog
- AWS Lake Formation for centralized lake governance
- Snowflake as the SQL compute and analytics engine
- dbt for transformations, tests, documentation, and lineage
- Bronze, Silver, and Gold data layers

The project must remain independent of the existing demand forecasting and new-product trend pipelines.

## Business questions

- Which products generate the highest and lowest gross margins?
- Which high-selling products have weak or declining margins?
- Which suppliers have increased prices?
- How have supplier-cost changes affected product profitability?
- Which categories generate the most gross profit?
- Where is revenue increasing while margin percentage is decreasing?

## Sources

- Products and product categories
- Suppliers
- Purchase orders and purchase-order lines
- Customer invoices and invoice lines
- External supplier price-list CSV files

## Required outputs

### Silver

- Clean products and suppliers
- Effective-dated supplier cost history
- Sales matched to the supplier cost effective on or before the sale date
- Transaction-level net sales, estimated COGS, gross profit, and margin

### Gold

- `gold.mart_product_margin_monthly`
- `gold.mart_supplier_cost_performance`
- `gold.mart_margin_erosion`
- `gold.mart_category_profitability`

## Governance requirements

Demonstrate:

- An ingestion role with Bronze access but no Gold access
- A Snowflake integration role that receives governed catalog and S3 access
- A finance analyst role with Gold read access only
- LF-Tags for zone, business domain, and classification
- Access auditing through CloudTrail/Lake Formation activity

## Acceptance criteria

The project is complete when:

- SQL Server and supplier-file data land in S3
- Raw source files remain available for reprocessing
- Bronze, Silver, and Gold are stored as Iceberg tables in S3
- All Iceberg tables are cataloged in AWS Glue
- Lake Formation governs the catalog and Iceberg locations
- Snowflake reads and writes the governed Iceberg tables
- dbt builds and tests the Silver and Gold logic
- Historical sales are matched to valid point-in-time costs
- Gross-margin calculations reconcile
- Iceberg updates, snapshots, and time travel are demonstrated
- Finance users can query Gold marts without raw/Bronze access
- Existing ML pipelines remain unchanged

## Constraints

- Batch processing only
- One AWS account and one Snowflake account
- One S3-backed lakehouse
- Snowflake compute; no Spark processing platform
- Terminal-driven pilot deployment
- Small auto-suspending compute
- No MWAA, Kafka, streaming, enterprise federation, or full Terraform automation
