SELECT
    store_id,
    ISNULL(address_line2, 'N/A') AS secondary_address
FROM dbo.DimStore;