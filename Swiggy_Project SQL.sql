create database project;
-- Total orders
SELECT COUNT(*) AS total_orders FROM orders;
-- Total Revenue
SELECT SUM(`Total Amount`) as total_revenue FROM orders;
-- Average Order value
SELECT AVG(`Total Amount`) AS aov FROM orders;
-- total customers
SELECT COUNT(DISTINCT `Customer ID`) AS total_customers FROM orders;
-- Top Performing Restaurant
SELECT 
    o.`Restaurant ID`,
    r.`Restaurant Name`,
    SUM(o.`Total Amount`) AS total_revenue
FROM orders o
JOIN restaurant r 
    ON o.`Restaurant ID` = r.RestaurantID
GROUP BY o.`Restaurant ID`, r.`Restaurant Name`
ORDER BY total_revenue DESC
LIMIT 1;
-- Order Cancellation rate
SELECT ROUND(100.0 * SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_pct FROM orders;
-- Average Ratings
SELECT 
    ROUND(AVG(Ratings), 2) AS avg_customer_rating
FROM `delivery agent`;
-- Customer lifetime value 
WITH 
  aov AS (SELECT AVG(`Total Amount`) AS aov FROM orders),
  repeat_pct AS (
    WITH c AS (
      SELECT `Customer ID`, COUNT(*) AS orders_cnt
      FROM orders
      GROUP BY `Customer ID`
    )
    SELECT 1.0 * SUM(CASE WHEN orders_cnt>1 THEN 1 ELSE 0 END) / COUNT(*) AS repeat_pct
    FROM c
  ),
  freq AS (SELECT 1.0 * COUNT(*) / COUNT(DISTINCT `Customer ID`) AS avg_freq FROM orders)
SELECT ROUND(aov.aov * repeat_pct.repeat_pct * freq.avg_freq,2) AS estimated_clv
FROM aov, repeat_pct, freq;


