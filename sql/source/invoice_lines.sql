SELECT
    il.InvoiceLineID,
    il.InvoiceID,
    i.InvoiceDate,
    il.StockItemID,
    il.Quantity,
    il.UnitPrice,
    il.TaxRate,
    il.TaxAmount,
    il.LineProfit,
    il.ExtendedPrice,
    CONVERT(varchar(33), il.LastEditedWhen, 126) AS LastEditedWhen
FROM Sales.InvoiceLines AS il
JOIN Sales.Invoices AS i
  ON i.InvoiceID = il.InvoiceID;
