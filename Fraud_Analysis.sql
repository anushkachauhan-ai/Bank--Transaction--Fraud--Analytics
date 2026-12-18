select * from Transactions;


--Q1 — Total transactions

	SELECT COUNT(*) AS total_transactions
	FROM Transactions;

--Q2 — Fraud rate

	SELECT
    avg(cast(Fraud_Flag as float)) * 100 AS fraud_rate
	FROM transactions;
 
--Q3 — Fraud by transaction type
 
	SELECT 
	Transaction_Type,
	COUNT(*) AS	Total_Transactions,
	SUM(CAST(Fraud_Flag as float)) AS Fraud_Transactions,
	ROUND(AVG(CAST(Fraud_Flag as float)) * 100,2) AS Fraud_rate
	FROM Transactions
		GROUP BY Transaction_Type
		ORDER BY fraud_rate DESC;

--Q4 — High-value fraudulent transactions

	
	WITH threshold AS (
    SELECT DISTINCT
        PERCENTILE_CONT(0.95)
        WITHIN GROUP (ORDER BY Amount) OVER () AS p95
    FROM Transactions
	)
	SELECT
		t.Customer_ID,
		t.Transaction_Date,
		t.Transaction_Type,
		t.Amount,
		t.Fraud_Flag
	FROM Transactions t
		CROSS JOIN threshold
	WHERE t.Fraud_Flag = 1
		AND t.Amount > threshold.p95
	ORDER BY t.Amount DESC;

--Q5 — Fraud by channel

	SELECT 
		Channel,
	COUNT(*) AS	Total_Transactions,
	SUM(CAST(Fraud_Flag as float)) AS Fraud_Transactions,
	ROUND(AVG(CAST(Fraud_Flag as float)) * 100,2) AS Fraud_rate
	FROM Transactions
		GROUP BY Channel
		ORDER BY fraud_rate DESC;

--Q6 — Fraud by city

	SELECT 
		City,
	COUNT(*) AS	Total_Transactions,
	SUM(CAST(Fraud_Flag as float)) AS Fraud_Transactions,
	ROUND(AVG(CAST(Fraud_Flag as float)) * 100,2) AS Fraud_rate
	FROM Transactions
		GROUP BY City
		ORDER BY fraud_rate DESC;
	
--Q7 — Top customers by transaction value

	SELECT 
		Customer_ID,
		ROUND(SUM(Amount),2) AS Total_Transaction
		FROM Transactions
			GROUP BY Customer_ID
			ORDER BY Total_Transaction DESC;

--Q8 — Customers with unusually high transaction frequency
	
	WITH customer_frequency AS (
    SELECT
        Customer_ID,
        COUNT(*) AS Number_of_Transaction
    FROM Transactions
    GROUP BY Customer_ID
	),

	threshold AS (
    SELECT DISTINCT
        PERCENTILE_CONT(0.95)
        WITHIN GROUP (ORDER BY Number_of_Transaction)
        OVER () AS p95
    FROM customer_frequency
	)

	SELECT
		cf.Customer_ID,
		cf.Number_of_Transaction
	FROM customer_frequency cf
	CROSS JOIN threshold
		WHERE cf.Number_of_Transaction > threshold.p95
		ORDER BY cf.Number_of_Transaction DESC;

--Q9 — Multiple transactions from same device

	SELECT 
		Device_ID,
		Count(*) AS Number_of_Transaction
		FROM Transactions
			GROUP BY Device_ID
			Having COUNT(*)>1
			ORDER BY Number_of_Transaction DESC;

--Q10 — Multiple customers using same IP

	SELECT 
		IP_Address,
		Count(DISTINCT Customer_ID) AS Number_of_Customers
		FROM Transactions
			GROUP BY IP_Address
			Having COUNT(DISTINCT Customer_ID) >1
			ORDER BY Number_of_Customers DESC;

--Q11 — Repeated beneficiary transactions

	SELECT 
		Beneficiary_ID,
		Count(*) AS Number_of_Transaction
		FROM Transactions
			GROUP BY Beneficiary_ID
			Having COUNT(*)>1
			ORDER BY Number_of_Transaction DESC;

--Q12 — Fraudulent transactions during unusual hours

	SELECT 
	COUNT(*) Fraudulent_transactions_during_unusual_hours
		FROM Transactions
		WHERE Fraud_Flag = 1
		AND CAST(Transaction_Time AS TIME) >= '00:00:00'
		AND CAST(Transaction_Time AS TIME) < '06:00:00';


--Q13 — Average transaction amount by fraud status

	SELECT Fraud_Flag,
		COUNT(*) AS Fraud_Status,
		ROUND(AVG(Amount),2) as Avg_Amount
	FROM Transactions
		GROUP BY Fraud_Flag
		ORDER BY Avg_Amount DESC;

--Q14 — Daily fraud trend

	SELECT 
		Fraud_Flag,
		CAST(Transaction_Date AS DATE) AS DATE,
		COUNT(*) AS Daily_Trend
			FROM Transactions
			WHERE Fraud_Flag = 1
		GROUP BY Transaction_Date,Fraud_Flag
		ORDER BY Daily_Trend DESC;
		
--Q15 — Customer-level fraud rate

	SELECT 
		Customer_ID,
	COUNT(*) AS	Total_Transactions,
	SUM(CAST(Fraud_Flag as float)) AS Fraud_Transactions,
	ROUND(AVG(CAST(Fraud_Flag as float)) * 100,2) AS Fraud_rate
	FROM Transactions
		GROUP BY Customer_ID
		ORDER BY fraud_rate DESC;

--Q16 — Ranking customers by transaction amount

	SELECT 
		Customer_ID,
		ROUND(SUM(Amount), 2) AS Total_Amount,
	RANK() OVER (ORDER BY SUM(Amount) DESC) AS Customer_Rank
	From Transactions
	GROUP BY Customer_ID;
	
--Q17 — Assign row_number to transaction for each customer 

	SELECT 
		Customer_ID, 
		Transaction_ID,
		ROUND(Amount,2) AS Amount,
	ROW_NUMBER() OVER (PARTITION BY Customer_ID
	ORDER BY Amount DESC) AS Row_Num
	From Transactions;
	