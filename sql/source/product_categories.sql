SELECT
    sisg.StockItemID,
    sg.StockGroupID,
    REPLACE(REPLACE(sg.StockGroupName, CHAR(13), ' '), CHAR(10), ' ') AS StockGroupName
FROM Warehouse.StockItemStockGroups AS sisg
JOIN Warehouse.StockGroups AS sg
  ON sg.StockGroupID = sisg.StockGroupID;
