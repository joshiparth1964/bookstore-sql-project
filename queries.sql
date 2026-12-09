-- 1. Monthly paid revenue and month-over-month change (CTE + LAG)
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.ordered_at)::DATE AS order_month,
        SUM(oi.line_total_inr) AS revenue_inr
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'paid'
    GROUP BY DATE_TRUNC('month', o.ordered_at)::DATE
)
SELECT
    order_month,
    revenue_inr,
    LAG(revenue_inr) OVER (ORDER BY order_month) AS prev_month_inr,
    revenue_inr - LAG(revenue_inr) OVER (ORDER BY order_month) AS mom_diff_inr
FROM monthly_sales
ORDER BY order_month;

-- 2. Running cumulative paid revenue over time (Window SUM)
WITH daily_sales AS (
    SELECT
        o.ordered_at::DATE AS order_date,
        SUM(oi.line_total_inr) AS daily_revenue_inr
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'paid'
    GROUP BY o.ordered_at::DATE
)
SELECT
    order_date,
    daily_revenue_inr,
    SUM(daily_revenue_inr) OVER (ORDER BY order_date) AS cumulative_revenue_inr
FROM daily_sales
ORDER BY order_date;

-- 3. Author share of total paid revenue (CTE + Window total)
WITH author_sales AS (
    SELECT
        a.author_name,
        a.country,
        SUM(oi.line_total_inr) AS author_revenue_inr
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN books b ON b.book_id = oi.book_id
    JOIN authors a ON a.author_id = b.author_id
    WHERE o.order_status = 'paid'
    GROUP BY a.author_name, a.country
)
SELECT
    author_name,
    country,
    author_revenue_inr,
    ROUND(
        author_revenue_inr * 100.0 / NULLIF(SUM(author_revenue_inr) OVER (), 0),
        2
    ) AS revenue_share_pct
FROM author_sales
ORDER BY author_revenue_inr DESC;

-- 4. Days between repeat orders per customer (LAG + customer join)
SELECT
    c.full_name,
    c.city,
    o.order_id,
    o.ordered_at,
    LAG(o.ordered_at) OVER (
        PARTITION BY c.customer_id
        ORDER BY o.ordered_at
    ) AS previous_order_at,
    ROUND(
        EXTRACT(EPOCH FROM (
            o.ordered_at - LAG(o.ordered_at) OVER (
                PARTITION BY c.customer_id
                ORDER BY o.ordered_at
            )
        )) / 86400.0,
        1
    ) AS days_since_last_order
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'paid'
ORDER BY c.customer_id, o.ordered_at;