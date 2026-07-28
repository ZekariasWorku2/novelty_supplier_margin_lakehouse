#!/usr/bin/env python3
"""Create a representative external supplier price-list feed from purchase history."""
from __future__ import annotations

import csv
import os
from collections import defaultdict
from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
load_date = os.getenv("LOAD_DATE") or date.today().isoformat()
env_file = ROOT / ".env"
if env_file.exists():
    for line in env_file.read_text().splitlines():
        if "=" in line and not line.lstrip().startswith("#"):
            k, v = line.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))
load_date = os.getenv("LOAD_DATE") or load_date
src = ROOT / "data" / "extracts" / load_date / "sqlserver" / "purchase_order_lines.tsv"
out_dir = ROOT / "data" / "supplier_files"
out_dir.mkdir(parents=True, exist_ok=True)
out = out_dir / f"generated_supplier_price_list_{load_date}.csv"

if not src.exists():
    raise SystemExit(f"Missing {src}. Run scripts/06_extract_sqlserver.sh first.")

latest: dict[tuple[str, str], dict[str, str]] = {}
with src.open(newline="") as fh:
    reader = csv.DictReader(fh, delimiter="\t")
    for row in reader:
        key = (row["supplier_id"], row["stock_item_id"])
        if not row.get("expected_unit_cost") or row["expected_unit_cost"].upper() == "NULL":
            continue
        if key not in latest or row["order_date"] > latest[key]["order_date"]:
            latest[key] = row

with out.open("w", newline="") as fh:
    fields = ["supplier_id", "stock_item_id", "unit_cost", "effective_date", "discount_percentage", "currency_code", "file_date"]
    writer = csv.DictWriter(fh, fieldnames=fields)
    writer.writeheader()
    for idx, row in enumerate(sorted(latest.values(), key=lambda r: (int(r["supplier_id"]), int(r["stock_item_id"])))):
        try:
            cost = Decimal(row["expected_unit_cost"])
        except InvalidOperation:
            continue
        # Small deterministic adjustment makes the file a realistic external override feed.
        adjustment = Decimal("1.00") + (Decimal(idx % 5) / Decimal("100"))
        writer.writerow({
            "supplier_id": row["supplier_id"],
            "stock_item_id": row["stock_item_id"],
            "unit_cost": f"{cost * adjustment:.4f}",
            "effective_date": load_date,
            "discount_percentage": f"{(idx % 4) * 0.5:.2f}",
            "currency_code": "USD",
            "file_date": load_date,
        })

print(out)
