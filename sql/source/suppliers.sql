SELECT
    s.SupplierID,
    REPLACE(REPLACE(s.SupplierName, CHAR(13), ' '), CHAR(10), ' ') AS SupplierName,
    s.SupplierCategoryID,
    REPLACE(REPLACE(ISNULL(s.SupplierReference, ''), CHAR(13), ' '), CHAR(10), ' ') AS SupplierReference,
    s.PaymentDays AS PaymentDays,
    CONVERT(varchar(33), s.ValidFrom, 126) AS ValidFrom,
    CONVERT(varchar(33), s.ValidTo, 126) AS ValidTo
FROM Purchasing.Suppliers AS s;
