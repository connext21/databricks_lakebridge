SELECT
    product_id,
    product_name,
    unit_price
FROM dbo.DimProduct
ORDER BY unit_price DESC;
