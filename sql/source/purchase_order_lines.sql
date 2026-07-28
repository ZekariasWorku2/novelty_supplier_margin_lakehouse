SELECT
    pol.PurchaseOrderLineID,
    pol.PurchaseOrderID,
    po.SupplierID,
    pol.StockItemID,
    CONVERT(varchar(10), po.OrderDate, 23) AS OrderDate,
    pol.OrderedOuters,
    pol.ReceivedOuters,
    pol.ExpectedUnitPricePerOuter,
    si.QuantityPerOuter,
    CAST(pol.ExpectedUnitPricePerOuter / NULLIF(CAST(si.QuantityPerOuter AS decimal(18,4)), 0) AS decimal(18,4)) AS ExpectedUnitCost,
    CONVERT(varchar(10), pol.LastReceiptDate, 23) AS LastReceiptDate,
    pol.IsOrderLineFinalized,
    CONVERT(varchar(33), pol.LastEditedWhen, 126) AS LastEditedWhen
FROM Purchasing.PurchaseOrderLines AS pol
JOIN Purchasing.PurchaseOrders AS po
  ON po.PurchaseOrderID = pol.PurchaseOrderID
JOIN Warehouse.StockItems AS si
  ON si.StockItemID = pol.StockItemID;
