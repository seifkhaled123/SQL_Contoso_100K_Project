WITH customer_last_purchase AS (
	SELECT 
		customerkey,
		clean_name,
		orderdate,
		row_number() OVER (PARTITION BY customerkey ORDER BY orderdate DESC) AS rn,
		first_purchase_date,
		cohort_yaer
	FROM cohort_analysis
), churned_customer AS (
	SELECT
		customerkey,
		clean_name,
		orderdate AS last_purchase_date,
		CASE
			WHEN orderdate < (SELECT max(orderdate) FROM sales) - INTERVAL '6 MONTH' THEN 'Churned'
			ELSE 'Active'
		END AS customer_status,
		cohort_yaer
	FROM customer_last_purchase
	WHERE rn = 1 AND 
		first_purchase_date <  (SELECT max(orderdate) FROM sales) - INTERVAL '6 MONTH'
)
SELECT
	cohort_yaer,
	customer_status,
	count(customerkey) AS num_customers,
	sum(count(customerkey)) OVER(PARTITION BY cohort_yaer) AS total_customer,
	round(count(customerkey) / sum(count(customerkey)) OVER(PARTITION BY cohort_yaer) ,2) AS status_percentage  
FROM churned_customer
GROUP BY
	cohort_yaer,
	customer_status