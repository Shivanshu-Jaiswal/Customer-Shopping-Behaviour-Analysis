/* ===============================
   Preview data
================================ */
SELECT TOP 20 *
FROM dbo.customer;

/* ===============================
   Q1. Total revenue by gender
================================ */
SELECT Gender,
       SUM(Purchase_Amount_USD) AS Revenue
FROM dbo.customer
GROUP BY Gender;

/* ===============================
   Q2. Discount users who spent more than average
================================ */
SELECT Customer_ID,
       Purchase_Amount_USD
FROM dbo.customer
WHERE Discount_Applied = 'Yes'
  AND Purchase_Amount_USD >= (
      SELECT AVG(Purchase_Amount_USD)
      FROM dbo.customer
  );

/* ===============================
   Q3. Top 5 products by average review rating
================================ */
SELECT TOP 5
       Item_Purchased,
       ROUND(AVG(CAST(Review_Rating AS DECIMAL(10,2))), 2) AS Average_Product_Rating
FROM dbo.customer
GROUP BY Item_Purchased
ORDER BY AVG(CAST(Review_Rating AS DECIMAL(10,2))) DESC;

/* ===============================
   Q4. Avg purchase amount by shipping type
================================ */
SELECT Shipping_Type,
       ROUND(AVG(Purchase_Amount_USD), 2) AS avg_purchase
FROM dbo.customer
WHERE Shipping_Type IN ('Standard', 'Express')
GROUP BY Shipping_Type;

/* ===============================
   Q5. Subscribers vs Non-subscribers
================================ */
SELECT Subscription_Status,
       COUNT(Customer_ID) AS total_customers,
       ROUND(AVG(Purchase_Amount_USD), 2) AS avg_spend,
       ROUND(SUM(Purchase_Amount_USD), 2) AS total_revenue
FROM dbo.customer
GROUP BY Subscription_Status
ORDER BY total_revenue DESC, avg_spend DESC;

/* ===============================
   Q6. Top 5 products with highest discount usage %
================================ */
SELECT TOP 5
       Item_Purchased,
       ROUND(
           100.0 * SUM(CASE WHEN Discount_Applied = 'Yes' THEN 1 ELSE 0 END)
           / COUNT(*),
           2
       ) AS discount_rate
FROM dbo.customer
GROUP BY Item_Purchased
ORDER BY discount_rate DESC;

/* ===============================
   Q7. Customer segmentation
================================ */
WITH customer_type AS (
    SELECT Customer_ID,
           CASE
               WHEN Previous_Purchases = 1 THEN 'New'
               WHEN Previous_Purchases BETWEEN 2 AND 10 THEN 'Returning'
               ELSE 'Loyal'
           END AS customer_segment
    FROM dbo.customer
)
SELECT customer_segment,
       COUNT(*) AS Number_of_Customers
FROM customer_type
GROUP BY customer_segment;

/* ===============================
   Q8. Top 3 products per category
================================ */
WITH item_counts AS (
    SELECT Category,
           Item_Purchased,
           COUNT(Customer_ID) AS total_orders,
           ROW_NUMBER() OVER (
               PARTITION BY Category
               ORDER BY COUNT(Customer_ID) DESC
           ) AS item_rank
    FROM dbo.customer
    GROUP BY Category, Item_Purchased
)
SELECT item_rank,
       Category,
       Item_Purchased,
       total_orders
FROM item_counts
WHERE item_rank <= 3;

/* ===============================
   Q9. Repeat buyers (>5 purchases) vs subscription
================================ */
SELECT Subscription_Status,
       COUNT(Customer_ID) AS repeat_buyers
FROM dbo.customer
WHERE Previous_Purchases > 5
GROUP BY Subscription_Status;

/* ===============================
   Q10. Revenue by age group
================================ */
SELECT Age_group,
       SUM(Purchase_Amount_USD) AS total_revenue
FROM dbo.customer
GROUP BY Age_group
ORDER BY total_revenue DESC;
