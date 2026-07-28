SELECT
    i.InvoiceID,
    i.CustomerID,
    i.BillToCustomerID,
    i.OrderID,
    CONVERT(varchar(10), i.InvoiceDate, 23) AS InvoiceDate,
    i.IsCreditNote,
    CONVERT(varchar(33), i.LastEditedWhen, 126) AS LastEditedWhen
FROM Sales.Invoices AS i;
