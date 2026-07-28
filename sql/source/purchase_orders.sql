SELECT
    po.PurchaseOrderID,
    po.SupplierID,
    CONVERT(varchar(10), po.OrderDate, 23) AS OrderDate,
    CONVERT(varchar(10), po.ExpectedDeliveryDate, 23) AS ExpectedDeliveryDate,
    po.IsOrderFinalized,
    CONVERT(varchar(33), po.LastEditedWhen, 126) AS LastEditedWhen
FROM Purchasing.PurchaseOrders AS po;
