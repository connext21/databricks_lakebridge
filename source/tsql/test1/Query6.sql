WITH TopCustomers AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(ft.total_amount) AS total_spent
    FROM dbo.DimCustomer c
    JOIN dbo.FactTransaction ft ON ft.customer_id = c.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
    ORDER BY total_spent DESC
)
SELECT * FROM TopCustomers;