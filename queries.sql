-- 1. Total paid revenue by genre
SELECT
    b.genre,
    SUM(oi.line_total_inr) AS total_revenue_inr
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN books b ON b.book_id = oi.book_id
WHERE o.order_status = 'paid'
GROUP BY b.genre
ORDER BY total_revenue_inr DESC;

-- 2. Rank books by revenue inside each genre
SELECT
    b.genre,
    b.title,
    SUM(oi.line_total_inr) AS book_revenue_inr,
    DENSE_RANK() OVER (
        PARTITION BY b.genre
        ORDER BY SUM(oi.line_total_inr) DESC
    ) AS rank_in_genre
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN books b ON b.book_id = oi.book_id
WHERE o.order_status = 'paid'
GROUP BY b.genre, b.title;

-- 3. Repeat customer spending summary
SELECT
    customer_name,
    COUNT(*) AS paid_orders_count
FROM orders
WHERE order_status = 'paid'
GROUP BY customer_name
HAVING COUNT(*) > 1;