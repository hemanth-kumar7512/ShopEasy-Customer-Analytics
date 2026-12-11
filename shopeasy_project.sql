create database shopeasy;
use shopeasy;


-- geography --
CREATE TABLE geography (
    geography_id INT PRIMARY KEY,
    city VARCHAR(50),
    country VARCHAR(50)
);

-- Customers --
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    gender VARCHAR(20),
    age INT,
    geography_id INT,
    FOREIGN KEY (geography_id) REFERENCES geography(geography_id)
);


-- Products --
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- campaigns --
CREATE TABLE campaigns (
    campaign_id INT PRIMARY KEY,
    campaign_name VARCHAR(100),
    content_type VARCHAR(50),
    start_date DATE,
    end_date DATE,
    spend_inr DECIMAL(12,2)
);

-- Engagement data --
CREATE TABLE engagement_data (
    engagement_id INT PRIMARY KEY,
    campaign_id INT,
    product_id INT,
    content_type VARCHAR(50),
    engagement_date DATE,
    views_clicks_combined TEXT,
    likes INT,
    FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- customer journey --
CREATE TABLE customer_journey (
    journey_id INT PRIMARY KEY,
    session_id VARCHAR(50),
    customer_id INT,
    product_id INT,
    visit_date DATE,
    stage VARCHAR(50),
    action VARCHAR(100),
    duration_seconds TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- orders --
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    session_id VARCHAR(50),
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    order_amount_inr DECIMAL(12,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Customer_reviews --
CREATE TABLE customer_reviews (
    review_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    review_date DATE,
    rating INT,
    review_text TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

show tables;

select * from campaigns;
select * from geography;
select * from customers;
select * from orders;
select * from products;
select * from engagement_data;
select * from customer_journey;
select * from customer_reviews;

----------------------------------
      -- DATA CLEANING --
-----------------------------------
SELECT session_id, customer_id, product_id, visit_date, stage, action, duration_seconds, COUNT(*) as count
FROM customer_journey
GROUP BY session_id, customer_id, product_id, visit_date, stage, action, duration_seconds
HAVING count > 1;
DELETE c1 FROM customer_journey as c1
INNER JOIN customer_journey as c2 
WHERE c1.journey_id > c2.journey_id
AND c1.session_id = c2.session_id
AND c1.customer_id = c2.customer_id
AND c1.product_id = c2.product_id
AND c1.visit_date = c2.visit_date
AND c1.stage = c2.stage
AND c1.action = c2.action
AND c1.duration_seconds = c2.duration_seconds;

SELECT COUNT(*) FROM customer_journey;

-- standarize the spellings --
select distinct stage from customer_journey;
SELECT DISTINCT stage, COUNT(*) FROM customer_journey GROUP BY stage;
UPDATE customer_journey SET stage = 'Homepage' WHERE LOWER(TRIM(stage)) = 'homepage';
UPDATE customer_journey SET stage = 'ProductPage' WHERE LOWER(TRIM(stage)) = 'productpage';
UPDATE customer_journey SET stage = 'Ckeckout' WHERE LOWER(TRIM(stage)) = 'checkout';
SELECT DISTINCT content_type,count(content_type) FROM campaigns group by content_type;
SELECT DISTINCT content_type,count(content_type) FROM engagement_data group by content_type;
UPDATE engagement_data SET content_type = 'Email' WHERE LOWER(content_type) IN ('email','e-mail');
select distinct content_type from campaigns;
select distinct content_type from engagement_data;

SELECT views_clicks_combined FROM engagement_data LIMIT 10;
SELECT COUNT(*) FROM engagement_data WHERE views_clicks_combined = '' OR views_clicks_combined IS NULL;
ALTER TABLE engagement_data ADD COLUMN views INT;
ALTER TABLE engagement_data ADD COLUMN clicks INT;
UPDATE engagement_data
SET 
    views = SUBSTRING_INDEX(views_clicks_combined, '-', 1),
    clicks = SUBSTRING_INDEX(views_clicks_combined, '-', -1)
WHERE views_clicks_combined LIKE '%-%';
SELECT views_clicks_combined, views, clicks FROM engagement_data ;

SELECT COUNT(*) as blank_count 
FROM customer_journey 
WHERE duration_seconds = '' OR duration_seconds IS NULL;
UPDATE customer_journey 
SET duration_seconds = '0' 
WHERE duration_seconds = '' OR duration_seconds IS NULL;
ALTER TABLE customer_journey MODIFY duration_seconds INT;
SELECT COUNT(*) FROM customer_journey WHERE duration_seconds = 0;
SELECT AVG(duration_seconds), MIN(duration_seconds), MAX(duration_seconds) FROM customer_journey;

SELECT COUNT(*) FROM customer_reviews WHERE review_text LIKE '%  %';
UPDATE customer_reviews 
SET review_text = REPLACE(review_text, '  ', ' ')
WHERE review_text LIKE '%  %';
SELECT COUNT(*) FROM customer_reviews WHERE review_text LIKE '%  %';
SELECT DISTINCT rating FROM customer_reviews;

-----------------------------------
      -- ANALYSIS WITH SQL --
------------------------------------
 --- 1 ----
SELECT 
    YEAR(visit_date) AS year,
    stage,
    COUNT(DISTINCT session_id) AS sessions
FROM customer_journey
GROUP BY YEAR(visit_date), stage
ORDER BY year,
    CASE stage
        WHEN 'Homepage' THEN 1
        WHEN 'ProductPage' THEN 2
        WHEN 'Checkout' THEN 3
    END;
    --- 2 ---
SELECT 
    DATE_FORMAT(visit_date, '%Y-%m') AS month,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE 
        WHEN stage = 'Checkout' THEN session_id 
    END) AS Checkouts,
    ROUND(
        COUNT(DISTINCT CASE WHEN stage = 'Checkout' THEN session_id END) 
        * 100.0 / COUNT(DISTINCT session_id), 2
    ) AS conversion_rate
FROM customer_journey
GROUP BY DATE_FORMAT(visit_date, '%Y-%m')
ORDER BY month;

SELECT 
    o.product_id,
    COUNT(DISTINCT cj.session_id) AS total_sessions,
    COUNT(DISTINCT CASE 
        WHEN cj.stage = 'Checkout' THEN cj.session_id 
    END) AS Checkouts,
    ROUND(
        COUNT(DISTINCT CASE WHEN cj.stage = 'Checkout' THEN cj.session_id END)
        * 100.0 / COUNT(DISTINCT cj.session_id), 2
    ) AS conversion_rate
FROM customer_journey cj
JOIN orders o 
    ON cj.customer_id = o.customer_id
GROUP BY o.product_id
ORDER BY conversion_rate DESC;

--- 3 --

SELECT 
    YEAR(engagement_date) AS year,
    content_type,
    SUM(views) AS total_views,
    SUM(clicks) AS total_clicks,
    ROUND(SUM(clicks) * 100.0 / SUM(views), 2) AS engagement_rate
FROM engagement_data
GROUP BY YEAR(engagement_date), content_type
ORDER BY year, engagement_rate DESC;

--- 4 ---

SELECT 
    YEAR(c.start_date) AS year,
    SUM(c.spend_inr) AS total_spend,
    e.total_clicks,
    ROUND(SUM(c.spend_inr) / e.total_clicks, 2) AS cost_per_click
FROM campaigns c
JOIN (
    SELECT 
        YEAR(engagement_date) AS year,
        SUM(clicks) AS total_clicks
    FROM engagement_data e
    GROUP BY YEAR(engagement_date)
) e
ON YEAR(c.start_date) = e.year
GROUP BY YEAR(c.start_date), e.total_clicks
ORDER BY year;

--- 5 ---

SELECT p.product_name, ROUND(AVG(o.order_amount_inr),2) as aov, COUNT(*) as orders
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name
ORDER BY aov DESC;

SELECT g.city, ROUND(AVG(o.order_amount_inr),2) as aov, COUNT(*) as orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN geography g ON c.geography_id = g.geography_id
GROUP BY g.city
ORDER BY aov DESC;

SELECT 
  CASE 
    WHEN c.age < 18 THEN 'Under 18'
    WHEN c.age BETWEEN 18 AND 24 THEN '18-24'
    WHEN c.age BETWEEN 25 AND 34 THEN '25-34'
    WHEN c.age BETWEEN 35 AND 44 THEN '35-44'
    ELSE '45+'
  END as age_group,
  ROUND(AVG(o.order_amount_inr),2) as aov,
  COUNT(*) as orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY age_group
ORDER BY aov DESC;


--- 6 ---
WITH monthly_revenue AS (
  SELECT 
    DATE_FORMAT(order_date, '%Y-%m') as month,
    SUM(order_amount_inr) as revenue
  FROM orders
  GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT 
  month,
  revenue,
  SUM(revenue) OVER (ORDER BY month) as running_total,
  RANK() OVER (ORDER BY revenue DESC) as revenue_rank
FROM monthly_revenue
ORDER BY month;

use shopeasy;
select category from products;




