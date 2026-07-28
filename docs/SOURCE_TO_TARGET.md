# Source-to-Target Summary

| Source | Bronze | Silver use | Gold use |
|---|---|---|---|
| Warehouse.StockItems | bronze.products | Product, supplier, price and packaging standardization | Product margin and category profitability |
| Warehouse.StockItemStockGroups + StockGroups | bronze.product_categories | Primary analytical category | Category profitability |
| Purchasing.Suppliers | bronze.suppliers | Conformed suppliers | Supplier cost performance |
| Purchasing.PurchaseOrders | bronze.purchase_orders | Purchase dates and supplier context | Supplier cost trend support |
| Purchasing.PurchaseOrderLines | bronze.purchase_order_lines | Historical expected unit cost | Cost history and supplier performance |
| Sales.Invoices | bronze.invoices | Invoice context | Validation support |
| Sales.InvoiceLines | bronze.invoice_lines | Sales matched to point-in-time cost | All margin marts |
| Supplier CSV | bronze.supplier_price_lists | Higher-priority effective-dated cost overrides | Margin and cost-change calculations |

## Core business rule

For each invoice line, select the latest supplier cost where:

```text
supplier_cost.effective_date <= invoice_line.invoice_date
```

Future cost records must never be applied to earlier sales.
