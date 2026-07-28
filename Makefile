SHELL := /bin/bash

.PHONY: prereq init aws-foundation extract upload render snowflake-a trust snowflake-b dbt publish lf-grants validate demo cleanup

prereq:
	./scripts/00_prereq_check.sh

init:
	./scripts/01_init_local.sh

aws-foundation:
	./scripts/02_create_s3_lake.sh
	./scripts/03_create_iam_roles.sh
	./scripts/04_configure_lakeformation.sh
	./scripts/05_create_glue_namespaces.sh

extract:
	./scripts/06_extract_sqlserver.sh
	./scripts/07_generate_supplier_price_list.py

upload:
	./scripts/08_upload_landing.sh

render:
	./scripts/09_render_templates.sh

snowflake-a:
	./scripts/10_snowflake_phase_a.sh

trust:
	./scripts/11_update_snowflake_trust.sh

snowflake-b:
	./scripts/12_snowflake_phase_b.sh

dbt:
	./scripts/13_run_dbt.sh

publish:
	./scripts/14_publish_iceberg.sh

lf-grants:
	./scripts/15_grant_lakeformation_table_permissions.sh

validate:
	./scripts/16_validate.sh

demo:
	./scripts/17_demo_iceberg.sh

cleanup:
	./scripts/99_cleanup.sh
