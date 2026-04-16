SELECT ca.first_purchase__year  ,
count(DISTINCT ca.customerkey ) AS total_customer,
sum(ca.net_revenue ) AS total_net_revenue,
sum(ca.net_revenue ) / count(DISTINCT ca.customerkey ) AS customer_revenue
FROM cohart_analysis AS ca
WHERE ca.orderdate  = ca.first_purchase_date 
GROUP BY ca.first_purchase__year 