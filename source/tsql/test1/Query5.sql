SELECT
    customer_id,
    DATEDIFF(DAY, birth_date, GETDATE()) AS age_in_days
FROM dbo.DimCustomer;