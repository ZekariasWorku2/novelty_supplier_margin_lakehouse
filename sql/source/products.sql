SELECT
    si.StockItemID,
    REPLACE(REPLACE(si.StockItemName, CHAR(13), ' '), CHAR(10), ' ') AS StockItemName,
    si.SupplierID,
    REPLACE(REPLACE(ISNULL(si.Brand, ''), CHAR(13), ' '), CHAR(10), ' ') AS Brand,
    REPLACE(REPLACE(ISNULL(si.Size, ''), CHAR(13), ' '), CHAR(10), ' ') AS Size,
    si.QuantityPerOuter,
    si.UnitPrice,
    si.RecommendedRetailPrice,
    si.TaxRate,
    si.LeadTimeDays,
    si.IsChillerStock,
    CONVERT(varchar(33), si.ValidFrom, 126) AS ValidFrom,
    CONVERT(varchar(33), si.ValidTo, 126) AS ValidTo
FROM Warehouse.StockItems AS si;
