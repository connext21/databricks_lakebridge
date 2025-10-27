SELECT * INTO #TopCustomers
FROM (
    SELECT TOP 10 * FROM dbo.DimCustomer
) AS t;

SELECT * FROM #TopCustomers;