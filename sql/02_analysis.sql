-- Liberica earns the most profit. It brings in about 27% of revenue but about 35% of profit, because it has the best margin.
-- Robusta is the weak spot. It's about 20% of revenue but only about 12% of profit.
-- Arabica sells the most units (947) but ranks third in revenue and profit. It's a volume product with thin margins.
-- Light roast leads with about 38% of revenue, ahead of medium (32%) and dark (29%).
-- Roast has no effect on margin. Every Liberica row shows exactly 13%, every Excelsa 11%, Arabica 9% and Robusta 6%. That means profit in this dataset is a fixed percentage per coffee type, which suggests the profit column was generated and doesn't come from real cost data. Say so in your README, because it shows you looked closely, and don't claim roast drives profitability.

--Q1
SELECT coffee_type,
       roast_type,
       SUM(quantity)                              AS units_sold,
       ROUND(SUM(revenue), 2)                     AS revenue,
       ROUND(SUM(profit), 2)                      AS profit,
       ROUND(100 * SUM(profit) / SUM(revenue), 1) AS profit_margin_pct
FROM order_details
GROUP BY coffee_type, roast_type
ORDER BY revenue DESC;




SELECT ROUND(SUM(revenue), 2) AS total_revenue,
       ROUND(SUM(profit), 2)  AS total_profit,
       COUNT(DISTINCT order_id) AS total_orders
FROM order_details;

-- There's no clear trend or seasonality. Monthly revenue bounces between about $300 (Aug 2020) and about $1,800 (Feb 2020).
-- Ignore the percentage swings like +247% or -77%. With about 1,000 order lines over 44 months, a month has roughly 20 orders, so one or two big orders move the number a lot.
-- The year totals mislead. 2019 was about $12,187, 2020 about $12,118, 2021 about $13,766, and 2022 only about $6,819 through July. Don't call 2022 a drop, because it isn't a full year. The fair comparison is January to July of each year, which comes to roughly $7,306, $7,729, $6,882 and $6,819. That is flat to slightly down.
-- A row is missing from your paste. Your output stops at July 2022, but the data runs into August. Your running total ends at 44,890.10 and the overall total is 45,134.26, so a missing August 2022 row of about $244 would account for the gap. If you see it in pgAdmin, fine. If you don't, tell me.

-- Q2: How does revenue trend month by month?
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month,
           ROUND(SUM(revenue), 2)                AS revenue
    FROM order_details
    GROUP BY 1
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS previous_month,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2)   AS running_total
FROM monthly
ORDER BY month;


-- The business is flat to slightly declining, about 7% below 2019 over the same months. That's the honest reading, and it's different from the "2022 crashed" story the raw yearly totals would tell.
-- Q2b: Like-for-like revenue, January to July of each year
SELECT EXTRACT(YEAR FROM order_date)::int AS year,
       ROUND(SUM(revenue), 2) AS revenue_jan_to_jul
FROM order_details
WHERE EXTRACT(MONTH FROM order_date) <= 7
GROUP BY 1
ORDER BY 1;


-- The US dominates because it has most of the customers, not because they spend more. Revenue share and customer share are almost identical. The UK has the lowest order value, about 14% below the US, but with only 68 orders I'd call that a hint and not a finding.
-- Q3: Which countries bring in the most revenue?
SELECT country,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT order_id)    AS orders,
       ROUND(SUM(revenue), 2)      AS revenue,
       ROUND(SUM(profit), 2)       AS profit,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM order_details
GROUP BY country
ORDER BY revenue DESC;



-- Q4: Do loyalty card customers spend more?
SELECT loyalty_card,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT order_id)    AS orders,
       ROUND(SUM(revenue), 2)      AS revenue,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)    AS avg_order_value,
       ROUND(SUM(revenue) / COUNT(DISTINCT customer_id), 2) AS revenue_per_customer
FROM order_details
GROUP BY loyalty_card

-- Only 25 of 913 customers ever came back, and each of them spent about three times as much as a one-time buyer. Closing even a small part of that gap would be worth more than any pricing or product tweak. This is the biggest finding in the project, and the main recommendation for your README is to focus on getting first-time buyers to return. A word of caution: 97% single purchases over almost four years is unusually low for coffee, so the data may be a sample. Say that in your limitations section.
-- Q5a: How many customers bought once vs more than once?
WITH cust_orders AS (
    SELECT customer_id,
           COUNT(DISTINCT order_id) AS orders,
           SUM(revenue)             AS revenue
    FROM order_details
    GROUP BY customer_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*)                AS customers,
       ROUND(SUM(revenue), 2)  AS revenue
FROM cust_orders
GROUP BY 1;

-- The top customer spent just $317, which is 0.7% of all revenue, and the top 10 together made about $2,600, or 5.8%. Revenue is spread very thinly, with no whale accounts to protect. Four of the top 10 (Nealson Cuttler, Brice Romera, Alexa Sizey and Nanny Lush) are one-time buyers with a single large order, so a big first basket isn't a sign of loyalty either. Only 3 of the 10 hold loyalty cards, which matches the Q4 finding.The top customer spent just $317, which is 0.7% of all revenue, and the top 10 together made about $2,600, or 5.8%. Revenue is spread very thinly, with no whale accounts to protect. Four of the top 10 (Nealson Cuttler, Brice Romera, Alexa Sizey and Nanny Lush) are one-time buyers with a single large order, so a big first basket isn't a sign of loyalty either. Only 3 of the 10 hold loyalty cards, which matches the Q4 finding.

-- Q5b: Who are the top 10 customers by revenue?
SELECT customer_name,
       country,
       loyalty_card,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(revenue), 2)   AS revenue,
       RANK() OVER (ORDER BY SUM(revenue) DESC) AS revenue_rank
FROM order_details
GROUP BY customer_id, customer_name, country, loyalty_card
ORDER BY revenue_rank
LIMIT 10;

-- Q5c: Does the loyalty card lead to repeat purchases?
WITH cust AS (
    SELECT customer_id, loyalty_card, COUNT(DISTINCT order_id) AS orders
    FROM order_details
    GROUP BY customer_id, loyalty_card
)
SELECT loyalty_card,
       COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE orders > 1) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1) / COUNT(*), 1) AS repeat_rate_pct
FROM cust
GROUP BY loyalty_card;

-- The 2.5 kg bag sells the fewest units but earns over half of all revenue, because it costs the most per bag. Margin is a flat 10% at every size, so a 2.5 kg sale is simply worth more profit than a 0.2 kg one. Units are almost equal across sizes, which is unusual for real shop data and fits the simulated-data pattern we saw in the margins. Mention that in the README too, in one line, and don't build conclusions on it.
-- Q6: Which bag sizes drive revenue and profit?
SELECT size_kg,
       SUM(quantity)                              AS units_sold,
       ROUND(SUM(revenue), 2)                     AS revenue,
       ROUND(SUM(profit), 2)                      AS profit,
       ROUND(100 * SUM(profit) / SUM(revenue), 1) AS profit_margin_pct
FROM order_details
GROUP BY size_kg
ORDER BY size_kg;













