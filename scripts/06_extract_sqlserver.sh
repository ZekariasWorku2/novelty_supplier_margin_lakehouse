#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
load_env
require_cmd sqlcmd

OUT="$ROOT_DIR/data/extracts/$LOAD_DATE"
mkdir -p "$OUT/sqlserver"

if [[ -z "$SQLSERVER_HOST" || -z "$SQLSERVER_USER" || -z "$SQLSERVER_PASSWORD" ]]; then
  die "Set SQLSERVER_HOST, SQLSERVER_USER, and SQLSERVER_PASSWORD in .env"
fi

server="$SQLSERVER_HOST,$SQLSERVER_PORT"
trust_args=()
[[ "${SQLSERVER_TRUST_CERT:-true}" == "true" ]] && trust_args=(-C)

extract() {
  local name="$1" header="$2"
  local query
  query="$(cat "$ROOT_DIR/sql/source/$name.sql")"
  local tmp="$OUT/sqlserver/$name.body.tsv"
  local out="$OUT/sqlserver/$name.tsv"
  log "Extracting $name"
  printf '%b\n' "$header" > "$out"
  sqlcmd -S "$server" -d "$SQLSERVER_DATABASE" -U "$SQLSERVER_USER" -P "$SQLSERVER_PASSWORD" \
    "${trust_args[@]}" -b -V 16 -W -h -1 -s $'\t' -Q "SET NOCOUNT ON; $query" -o "$tmp"
  # Remove sqlcmd blank lines and carriage returns.
  tr -d '\r' < "$tmp" | sed '/^[[:space:]]*$/d' >> "$out"
  rm -f "$tmp"
  local rows
  rows=$(( $(wc -l < "$out") - 1 ))
  printf '%s\t%s\n' "$name" "$rows" >> "$OUT/source_row_counts.tsv"
}

: > "$OUT/source_row_counts.tsv"
printf 'dataset\trow_count\n' >> "$OUT/source_row_counts.tsv"

extract products 'stock_item_id\tstock_item_name\tsupplier_id\tbrand\tsize\tquantity_per_outer\tunit_price\trecommended_retail_price\ttax_rate\tlead_time_days\tis_chiller_stock\tvalid_from\tvalid_to'
extract product_categories 'stock_item_id\tstock_group_id\tstock_group_name'
extract suppliers 'supplier_id\tsupplier_name\tsupplier_category_id\tsupplier_reference\tpayment_days\tvalid_from\tvalid_to'
extract purchase_orders 'purchase_order_id\tsupplier_id\torder_date\texpected_delivery_date\tis_order_finalized\tlast_edited_when'
extract purchase_order_lines 'purchase_order_line_id\tpurchase_order_id\tsupplier_id\tstock_item_id\torder_date\tordered_outers\treceived_outers\texpected_unit_price_per_outer\tquantity_per_outer\texpected_unit_cost\tlast_receipt_date\tis_order_line_finalized\tlast_edited_when'
extract invoices 'invoice_id\tcustomer_id\tbill_to_customer_id\torder_id\tinvoice_date\tis_credit_note\tlast_edited_when'
extract invoice_lines 'invoice_line_id\tinvoice_id\tinvoice_date\tstock_item_id\tquantity\tunit_price\ttax_rate\ttax_amount\tline_profit\textended_price\tlast_edited_when'

log "SQL Server extracts written to $OUT/sqlserver"
cat "$OUT/source_row_counts.tsv"
