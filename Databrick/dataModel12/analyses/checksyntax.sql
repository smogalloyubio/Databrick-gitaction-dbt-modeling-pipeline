SELECT 'customers' AS tbl, CAST(max(DateOfBirth) AS DATE) AS max_dt FROM dbt_model.source.customers
UNION ALL
SELECT 'employees', CAST(max(HireDate) AS DATE) FROM dbt_model.source.employees
UNION ALL
SELECT 'loans', CAST(max(IssueDate) AS DATE) FROM dbt_model.source.loans
UNION ALL
SELECT 'transactions', CAST(max(TransactionDate) AS DATE) FROM dbt_model.source.transactions