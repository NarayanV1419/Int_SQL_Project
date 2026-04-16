WITH customer_ltv AS (
SELECT 
ca.customerkey,
ca.customer_name,
sum(ca.net_revenue ) AS total_ltv
FROM cohart_analysis ca 
GROUP BY ca.customerkey , ca.customer_name
), customer_segments AS (
SELECT 
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_ltv ) AS ltv_25th_percentile,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv ) AS ltv_75th_percentile
FROM customer_ltv 
), segament_values AS (
SELECT c.*,
CASE WHEN c.total_ltv < s.ltv_25th_percentile  THEN '1-Low Value'
	  WHEN c.total_ltv < s.ltv_75th_percentile THEN '2-Mid Value'
	  ELSE '3-High Value'
END AS customer_segment
FROM customer_ltv AS c,
customer_segments  AS s)
SELECT customer_segment,
sum(total_ltv ) AS total_ltv,
count(customerkey ) AS customer_count,
sum(total_ltv)/count(customerkey) AS avg_ltv
FROM segament_values 
GROUP BY customer_segment 