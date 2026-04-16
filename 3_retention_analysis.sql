WITH customer_last_purchase AS 
(SELECT ca.customerkey ,
ca.customer_name ,
ca.orderdate,
ca.first_purchase_date,
ca.first_purchase__year,
CASE WHEN ca.orderdate < (select max(orderdate) FROM sales) - INTERVAL '6 Month' THEN 'Churned'
	  ELSE 'Active'
END AS customer_status,
ROW_NUMBER() over(PARTITION BY ca.customerkey ORDER BY ca.orderdate desc) AS  rn
FROM cohart_analysis ca 
), Churned_customer AS 
(SELECT customerkey,customer_name, orderdate AS last_purchase_date, customer_status,first_purchase__year
FROM customer_last_purchase 
WHERE rn = 1
AND first_purchase_date < (select max(orderdate) FROM sales) - INTERVAL '6 Month'
)
SELECT first_purchase__year ,customer_status,
count(customerkey) AS num_customer,
sum(count(customerkey)) over(PARTITION BY first_purchase__year ) AS total_customer,
Round(count(customerkey) /sum(count(customerkey)) over(PARTITION BY first_purchase__year),2) AS status_percentage
FROM churned_customer
GROUP BY first_purchase__year ,customer_status 