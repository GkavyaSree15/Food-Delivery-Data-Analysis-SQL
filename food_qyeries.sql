Use food_delivery_sample_database;
SELECT *
FROM users
LIMIT 10;
DESCRIBE users;
describe orders;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_KEY,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'food_delivery_sample_database'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'food_delivery_sample_database'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
--                               Customer Order Analysis.

USE food_delivery_db;
-- Which customers placed orders and which restaurants did they order from?
SELECT
    u.id AS user_id,
    u.first_name AS customer_name,
    o.id AS order_id,
    r.name AS restaurant_name,
    o.total_amount,
    o.status
FROM users u
INNER JOIN orders o
    ON u.id = o.user_id
INNER JOIN restaurants r
    ON o.restaurant_id = r.id
LIMIT 10;

-- Which registered customers have never placed an order?
SELECT
    u.id,
    u.first_name,
    o.id AS order_id
FROM users u
LEFT JOIN orders o
    ON u.id = o.user_id
WHERE o.id IS NULL;

-- how many users?
SELECT COUNT(*) AS total_users
FROM users;
-- number of users who have ordered at least once?
SELECT COUNT(DISTINCT user_id) AS users_who_ordered
FROM orders;

-- How many orders has each customer placed, and who are the most active customers?
SELECT
    u.id AS user_id,
    u.first_name,
    COUNT(o.id) AS total_orders
FROM users u
LEFT JOIN orders o
    ON u.id = o.user_id
GROUP BY
    u.id,
    u.first_name
ORDER BY total_orders DESC;

-- Which customers placed more than 5 orders?
SELECT
    user_id,
    COUNT(*) AS total_orders
FROM orders
GROUP BY user_id
HAVING COUNT(*) > 5;

-- ordered table
select * from orders limit 5;

-- Find customers who placed more than 5 orders, considering only orders with status = 'Delivered'.
SELECT
    user_id,
    COUNT(*) AS total_orders
FROM orders
where status = "delivered"
GROUP BY user_id
HAVING COUNT(*) > 5;

SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status;
-- customer with highest number of orderes
SELECT
    u.id AS user_id,
    u.first_name,
    COUNT(o.id) AS total_orders
FROM users u
LEFT JOIN orders o
    ON u.id = o.user_id
GROUP BY u.id, u.first_name
HAVING COUNT(o.id) = (
    SELECT MAX(order_count)
    FROM (
        SELECT COUNT(*) AS order_count
        FROM orders
        GROUP BY user_id
    ) AS customer_orders
);
 
 -- How many customers have placed more than 10 orders?
SELECT COUNT(*) AS total_customers
FROM (
    SELECT user_id
    FROM orders
    GROUP BY user_id
    HAVING COUNT(*) > 10
) AS customer_orders;

-- Which customers placed exactly one order?
SELECT
    u.id AS user_id,
    u.first_name,
    (
        SELECT COUNT(*)
        FROM orders o
        WHERE o.user_id = u.id
    ) AS total_orders
FROM users u
WHERE (
    SELECT COUNT(*)
    FROM orders o
    WHERE o.user_id = u.id
) = 1;

--                                   Customer Order Segmentation

-- Which customers placed more orders than the average number of orders per customer?
SELECT
    u.id AS user_id,
    u.first_name,
    COUNT(o.id) AS total_orders
FROM users u
INNER JOIN orders o
    ON u.id = o.user_id
GROUP BY
    u.id,
    u.first_name
HAVING COUNT(o.id) > (
    SELECT AVG(customer_order_count)
    FROM (
        SELECT COUNT(*) AS customer_order_count
        FROM orders
        GROUP BY user_id
    ) AS customer_orders
)
ORDER BY total_orders DESC;
-- How can we categorize customers based on how frequently they place orders?
SELECT
    user_id,
    COUNT(*) AS total_orders,
    case when  COUNT(*)  >= 12 then "High-frequency"
    when  COUNT(*)  >= 9 then "medium-frequency"
   else "low-frequency"
    END AS customer_segment
FROM orders
GROUP BY user_id;

-- How many customers belong to each customer segment, and what percentage of customers does each segment represent?
select customer_segment, count(*) as total_customers, (COUNT(*) / 40.0)* 100 AS percentage
from (SELECT
    user_id,
    COUNT(*) AS total_orders,
    case when  COUNT(*)  >= 12 then "High-frequency"
    when  COUNT(*)  >= 9 then "medium-frequency"
   else "low-frequency"
    END AS customer_segment
FROM orders
GROUP BY user_id) as segament
group by customer_segment;

--                                         Customer Retention

-- Which customers placed orders in more than one distinct month?
DESCRIBE orders;
SELECT
    user_id,
    COUNT(DISTINCT DATE_FORMAT(created_at, '%Y-%m')) AS total_months_ordered
FROM orders
GROUP BY user_id
HAVING total_months_ordered > 1
ORDER BY total_months_ordered DESC;
-- Which customers have the longest gap between their first and most recent orders?
SELECT 
    user_id, 
    DATEDIFF(
        MAX(DISTINCT DATE_FORMAT(created_at, '%Y-%m-01')), 
        MIN(DISTINCT DATE_FORMAT(created_at, '%Y-%m-01'))
    ) AS Date_difference 
FROM orders 
GROUP BY user_id
ORDER BY Date_difference DESC
LIMIT 1;

SELECT * FROM orders LIMIT 10;
--                                    Customer Spending Analysis

-- Which customers generate the highest revenue?
SELECT 
    user_id, 
    SUM(total_amount) AS total_revenue, count(*) as total_orders
FROM orders
GROUP BY user_id
ORDER BY total_revenue DESC
LIMIT 1;

SELECT 
    user_id, 
    SUM(total_amount) AS total_revenue, count(*) as total_orders,
    SUM(total_amount)/ count(*) as Average_order_value
FROM orders
GROUP BY user_id;

-- How much does each customer contribute to the platform's total revenue?
WITH customer_revenue AS (
    SELECT
        user_id,
        SUM(total_amount) AS customer_revenue
    FROM orders
    GROUP BY user_id
)
SELECT
    user_id,
    customer_revenue,
    ROUND(
        customer_revenue * 100.0 /
        SUM(customer_revenue) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM customer_revenue
ORDER BY revenue_contribution_percentage DESC;

--                                                  Restaurant Performance Analysis

-- Which restaurants receive the highest number of orders?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(o.id) AS total_orders
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
GROUP BY r.id, r.name
ORDER BY total_orders DESC;
-- Which restaurants generate the highest revenue?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    SUM(o.total_amount) AS total_revenue
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
GROUP BY r.id, r.name
ORDER BY total_revenue DESC;

select * from restaurants limit 5;
select * from orders limit 5;

-- Which restaurants have the highest average order value (AOV)?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(o.id) AS total_orders,
    ROUND(AVG(o.total_amount), 2) AS average_order_value
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
GROUP BY r.id, r.name
ORDER BY average_order_value DESC;
-- Which restaurants have the highest number of unique customers?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT o.user_id) AS unique_customers
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
GROUP BY r.id, r.name
ORDER BY unique_customers DESC;
-- Which restaurants have the highest repeat-customer rate?
WITH customer_orders AS (
    SELECT
        restaurant_id,
        user_id,
        COUNT(*) AS order_count
    FROM orders
    GROUP BY restaurant_id, user_id
)
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(*) AS unique_customers,
    SUM(CASE WHEN co.order_count > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    ROUND(
        SUM(CASE WHEN co.order_count > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS repeat_customer_rate
FROM customer_orders co
INNER JOIN restaurants r
    ON r.id = co.restaurant_id
GROUP BY r.id, r.name
ORDER BY repeat_customer_rate DESC;
-- Which restaurants have the highest revenue per unique customer?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT o.user_id) AS unique_customers,
    SUM(o.total_amount) AS total_revenue,
    ROUND(
        SUM(o.total_amount) /
        COUNT(DISTINCT o.user_id), 2
    ) AS revenue_per_customer
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
GROUP BY r.id, r.name
ORDER BY revenue_per_customer DESC;

--                                               Restaurant Performance
DESCRIBE deliveries;
-- Which restaurants have the longest average delivery duration?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(d.id) AS total_deliveries,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            d.picked_up_at,
            d.delivered_at
        )), 2
    ) AS avg_delivery_minutes
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
INNER JOIN deliveries d
    ON o.id = d.order_id
GROUP BY r.id, r.name
ORDER BY avg_delivery_minutes DESC;
-- Which restaurants have the highest percentage of deliveries taking longer than 30 minutes?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(d.id) AS total_deliveries,
    SUM(
        CASE
            WHEN TIMESTAMPDIFF(
                MINUTE,
                d.picked_up_at,
                d.delivered_at
            ) > 30 THEN 1
            ELSE 0
        END
    ) AS delayed_deliveries,
    ROUND(
        SUM(
            CASE
                WHEN TIMESTAMPDIFF(
                    MINUTE,
                    d.picked_up_at,
                    d.delivered_at
                ) > 30 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(d.id), 2
    ) AS delayed_delivery_percentage
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
INNER JOIN deliveries d
    ON o.id = d.order_id
GROUP BY r.id, r.name
ORDER BY delayed_delivery_percentage DESC;
-- Which couriers have the highest average delivery duration?
select * from deliveries limit 5;
SELECT
    c.id AS courier_id,
    c.first_name,
    c.last_name,
    COUNT(d.id) AS total_deliveries,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                d.picked_up_at,
                d.delivered_at
            )
        ), 2
    ) AS avg_delivery_minutes
FROM couriers c
INNER JOIN deliveries d
    ON c.id = d.courier_id
GROUP BY c.id, c.first_name, c.last_name
ORDER BY avg_delivery_minutes DESC;

--                       Courier Performance
DESCRIBE couriers;
-- Which couriers handle the highest number of deliveries?
SELECT
    c.id AS courier_id,
    c.first_name,
    c.last_name,
    COUNT(d.id) AS total_deliveries
FROM couriers c
INNER JOIN deliveries d
    ON c.id = d.courier_id
GROUP BY
    c.id,
    c.first_name,
    c.last_name
ORDER BY total_deliveries DESC;

-- Which couriers have the highest repeat-customer count?
WITH courier_customers AS (
    SELECT
        d.courier_id,
        o.user_id,
        COUNT(*) AS delivery_count
    FROM deliveries d
    INNER JOIN orders o
        ON d.order_id = o.id
    GROUP BY d.courier_id, o.user_id
)
SELECT
    c.id AS courier_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS unique_customers,
    SUM(
        CASE
            WHEN cc.delivery_count > 1 THEN 1
            ELSE 0
        END
    ) AS repeat_customers
FROM courier_customers cc
INNER JOIN couriers c
    ON cc.courier_id = c.id
GROUP BY c.id, c.first_name, c.last_name
ORDER BY repeat_customers DESC;
-- Which vehicle types are used most frequently for deliveries?
SELECT
    c.vehicle_type,
    COUNT(d.id) AS total_deliveries,
    COUNT(DISTINCT c.id) AS total_couriers
FROM couriers c
INNER JOIN deliveries d
    ON c.id = d.courier_id
GROUP BY c.vehicle_type
ORDER BY total_deliveries DESC;
-- What is the average delivery duration for each vehicle type?
SELECT
    c.vehicle_type,
    COUNT(d.id) AS total_deliveries,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                d.picked_up_at,
                d.delivered_at
            )
        ), 2
    ) AS avg_delivery_minutes
FROM couriers c
INNER JOIN deliveries d
    ON c.id = d.courier_id
GROUP BY c.vehicle_type
ORDER BY avg_delivery_minutes ASC;

--                                               Delivery Status Analysis
-- What is the distribution of delivery statuses across the platform?

SELECT
    status,
    COUNT(*) AS total_deliveries,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM deliveries),
        2
    ) AS delivery_percentage
FROM deliveries
GROUP BY status
ORDER BY total_deliveries DESC;
DESCRIBE reviews;

--                                                  Restaurant Customer Satisfaction
-- Which restaurants have the highest average customer ratings?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(rv.id) AS total_reviews,
    ROUND(AVG(rv.rating), 2) AS average_rating
FROM restaurants r
INNER JOIN reviews rv
    ON r.id = rv.restaurant_id
GROUP BY r.id, r.name
ORDER BY average_rating DESC, total_reviews DESC;
-- What is the distribution of customer ratings across the platform?
SELECT
    rating,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM reviews),
        2
    ) AS rating_percentage
FROM reviews
GROUP BY rating
ORDER BY rating DESC;
-- Which restaurants receive the highest number of negative reviews (1 or 2 stars)?

SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(rv.id) AS negative_reviews
FROM restaurants r
INNER JOIN reviews rv
    ON r.id = rv.restaurant_id
WHERE rv.rating IN (1, 2)
GROUP BY r.id, r.name
ORDER BY negative_reviews DESC;

-- Do delivery times affect customer ratings?
-- Relationship between delivery duration and customer ratings

SELECT
    CASE
        WHEN TIMESTAMPDIFF(MINUTE, d.picked_up_at, d.delivered_at) <= 20
            THEN 'Fast (0-20 min)'
        WHEN TIMESTAMPDIFF(MINUTE, d.picked_up_at, d.delivered_at) <= 30
            THEN 'Moderate (21-30 min)'
        ELSE 'Slow (Above 30 min)'
    END AS delivery_time_category,
    COUNT(rv.id) AS total_reviews,
    ROUND(AVG(rv.rating), 2) AS average_rating
FROM deliveries d
INNER JOIN reviews rv
    ON d.order_id = rv.order_id
GROUP BY delivery_time_category
ORDER BY average_rating DESC;
-- Which restaurants have the best overall customer experience?
-- Restaurant-wise customer ratings and average delivery time

SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT rv.id) AS total_reviews,
    ROUND(AVG(rv.rating), 2) AS average_rating,
    COUNT(DISTINCT d.id) AS total_deliveries,
    ROUND(
        AVG(TIMESTAMPDIFF(MINUTE, d.picked_up_at, d.delivered_at)),
        2
    ) AS avg_delivery_minutes
FROM restaurants r
INNER JOIN reviews rv
    ON r.id = rv.restaurant_id
INNER JOIN orders o
    ON rv.order_id = o.id
INNER JOIN deliveries d
    ON o.id = d.order_id
GROUP BY r.id, r.name
HAVING COUNT(DISTINCT rv.id) >= 2
ORDER BY average_rating DESC, avg_delivery_minutes ASC;
-- Does order value relate to customer ratings?
SELECT
    CASE
        WHEN o.total_amount < 100 THEN 'Low Value (<100)'
        WHEN o.total_amount < 200 THEN 'Medium Value (100-199)'
        ELSE 'High Value (200+)'
    END AS order_value_category,
    COUNT(rv.id) AS total_reviews,
    ROUND(AVG(rv.rating), 2) AS average_rating
FROM orders o
INNER JOIN reviews rv
    ON o.id = rv.order_id
GROUP BY order_value_category
ORDER BY average_rating DESC;

-- How do customer ratings change over time?
SELECT
    DATE_FORMAT(created_at, '%Y-%m') AS review_month,
    COUNT(*) AS total_reviews,
    ROUND(AVG(rating), 2) AS average_rating,
    SUM(CASE WHEN rating >= 4 THEN 1 ELSE 0 END) AS positive_reviews,
    SUM(CASE WHEN rating <= 2 THEN 1 ELSE 0 END) AS negative_reviews
FROM reviews
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY review_month;
-- Which restaurants have high delivery times and low customer ratings?
SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT rv.id) AS total_reviews,
    ROUND(AVG(rv.rating), 2) AS average_rating,
    COUNT(DISTINCT d.id) AS total_deliveries,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE, d.picked_up_at, d.delivered_at
        )), 2
    ) AS avg_delivery_minutes
FROM restaurants r
INNER JOIN orders o
    ON r.id = o.restaurant_id
INNER JOIN deliveries d
    ON o.id = d.order_id
INNER JOIN reviews rv
    ON o.id = rv.order_id
GROUP BY r.id, r.name
HAVING AVG(rv.rating) < 3.5
   AND AVG(TIMESTAMPDIFF(
       MINUTE, d.picked_up_at, d.delivered_at
   )) > 30
ORDER BY average_rating ASC;

-- Peak food ordering hours
SELECT
    HOUR(created_at) AS order_hour,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
GROUP BY HOUR(created_at)
ORDER BY total_orders DESC;
-- Day-wise order and revenue analysis
SELECT
    DAYNAME(created_at) AS order_day,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
GROUP BY DAYOFWEEK(created_at), DAYNAME(created_at)
ORDER BY DAYOFWEEK(created_at);

--                                          Monthly order and revenue trends
-- How do order volume and revenue change from month to month?
describe orders;
select date_format(created_at,"%y %m") as order_month,
count(*) as total_orders,
round(sum(total_amount),2) as total_revenue
from orders
group by date_format(created_at,"%y %m")
ORDER BY order_month;
-- Month-over-month revenue growth
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(created_at, '%Y-%m') AS order_month,
        SUM(total_amount) AS total_revenue
    FROM orders
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
),
revenue_comparison AS (
    SELECT
        order_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    order_month,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0),
        2
    ) AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY order_month;
-- Do customers order more food on weekdays or weekends?
SELECT
    CASE
        WHEN DAYOFWEEK(created_at) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_category,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
GROUP BY day_category;

SHOW TABLES;
DESCRIBE order_items;
DESCRIBE menu_items;
-- Which food items generate the highest revenue?
SELECT
    mi.id AS menu_item_id,
    mi.name AS food_item,
    SUM(oi.quantity) AS total_quantity_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
INNER JOIN menu_items mi
    ON oi.menu_item_id = mi.id
GROUP BY mi.id, mi.name
ORDER BY total_revenue DESC
LIMIT 10;
-- Which food items are ordered most frequently?
SELECT
    mi.name AS food_item,
    SUM(oi.quantity) AS total_quantity_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
INNER JOIN menu_items mi
    ON oi.menu_item_id = mi.id
GROUP BY mi.name
ORDER BY total_quantity_sold DESC
LIMIT 10;
-- Which food categories generate the most revenue?
DESCRIBE menu_categories;

SELECT
    mc.name AS category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
INNER JOIN menu_items mi
    ON oi.menu_item_id = mi.id
INNER JOIN menu_categories mc
    ON mi.category_id = mc.id
GROUP BY mc.name
ORDER BY total_revenue DESC;

-- Which restaurants generate the highest revenue from food-item sales?

SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.quantity) AS total_items_sold,
    ROUND(
        SUM(oi.quantity * oi.unit_price), 2
    ) AS food_item_revenue
FROM restaurants r
INNER JOIN menu_categories mc
    ON r.id = mc.restaurant_id
INNER JOIN menu_items mi
    ON mc.id = mi.category_id
INNER JOIN order_items oi
    ON mi.id = oi.menu_item_id
GROUP BY r.id, r.name
ORDER BY food_item_revenue DESC
LIMIT 10;

DESCRIBE coupons;
DESCRIBE order_coupons;
-- How frequently are coupons used, and which coupons are most popular?
SELECT
    c.id AS coupon_id,
    c.code AS coupon_code,
    c.discount_type,
    c.discount_value,
    COUNT(oc.order_id) AS total_orders,
    ROUND(AVG(o.total_amount), 2) AS average_order_value,
    ROUND(SUM(o.total_amount), 2) AS total_order_value
FROM coupons c
INNER JOIN order_coupons oc
    ON c.id = oc.coupon_id
INNER JOIN orders o
    ON oc.order_id = o.id
GROUP BY
    c.id,
    c.code,
    c.discount_type,
    c.discount_value
ORDER BY total_orders DESC;
-- Do coupon orders have a different average order value from non-coupon orders?

SELECT
    CASE
        WHEN oc.order_id IS NOT NULL THEN 'Coupon Orders'
        ELSE 'Non-Coupon Orders'
    END AS order_type,
    COUNT(o.id) AS total_orders,
    ROUND(AVG(o.total_amount), 2) AS average_order_value,
    ROUND(SUM(o.total_amount), 2) AS total_order_value
FROM orders o
LEFT JOIN order_coupons oc
    ON o.id = oc.order_id
GROUP BY order_type;
-- Which payment methods do customers use most?
DESCRIBE payment_methods;

SELECT
    provider,
    COUNT(*) AS total_payment_methods,
    COUNT(DISTINCT user_id) AS unique_customers
FROM payment_methods
GROUP BY provider
ORDER BY total_payment_methods DESC;
--                                        Customer support analysis

DESCRIBE support_tickets;
-- Identifying the most frequently reported issues so the food delivery platform can prioritise improvements.
SELECT
    subject,
    COUNT(*) AS total_tickets,
    COUNT(DISTINCT user_id) AS unique_customers
FROM support_tickets
GROUP BY subject
ORDER BY total_tickets DESC;
-- What is the current status of customer support tickets?

SELECT
    status,
    COUNT(*) AS total_tickets,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM support_tickets),
        2
    ) AS ticket_percentage
FROM support_tickets
GROUP BY status
ORDER BY total_tickets DESC;
-- Let's investigate whether late deliveries are linked to support complaints.
SELECT
    CASE
        WHEN st.order_id IS NOT NULL THEN 'Support Ticket Raised'
        ELSE 'No Support Ticket'
    END AS support_category,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            d.picked_up_at,
            d.delivered_at
        )), 2
    ) AS avg_delivery_minutes
FROM orders o
JOIN deliveries d
    ON o.id = d.order_id
LEFT JOIN support_tickets st
    ON o.id = st.order_id
GROUP BY support_category;
-- Which restaurants have the highest customer support complaint rates?

SELECT
    r.id AS restaurant_id,
    r.name AS restaurant_name,
    COUNT(DISTINCT o.id) AS total_orders,
    COUNT(DISTINCT st.order_id) AS orders_with_tickets,
    ROUND(
        COUNT(DISTINCT st.order_id) * 100.0 /
        COUNT(DISTINCT o.id),
        2
    ) AS support_ticket_rate
FROM restaurants r
JOIN orders o
    ON r.id = o.restaurant_id
LEFT JOIN support_tickets st
    ON o.id = st.order_id
GROUP BY
    r.id,
    r.name
HAVING COUNT(DISTINCT st.order_id) > 0
ORDER BY support_ticket_rate DESC;