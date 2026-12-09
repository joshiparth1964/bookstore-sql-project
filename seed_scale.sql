BEGIN;

-- Top up stock so large test inserts succeed
UPDATE books SET stock_qty = 100000;

-- Insert 5,000 orders across customers 1..4
INSERT INTO orders (customer_id, order_status, ordered_at)
SELECT
    1 + (g % 4),
    CASE
        WHEN g % 10 = 0 THEN 'canceled'
        WHEN g % 15 = 0 THEN 'pending'
        ELSE 'paid'
    END,
    TIMESTAMP '2026-01-01 09:00:00' + ((g % 330) || ' days')::INTERVAL + ((g % 24) || ' hours')::INTERVAL
FROM generate_series(1, 5000) AS g;

-- Insert 12,000 line items on newly created orders
WITH recent_orders AS (
    SELECT order_id, ROW_NUMBER() OVER (ORDER BY order_id) AS rn
    FROM orders
    WHERE order_id > 5
)
INSERT INTO order_items (order_id, book_id, quantity, line_total_inr)
SELECT
    ro.order_id,
    b.book_id,
    1 + (g % 2) AS qty,
    (1 + (g % 2)) * b.price_inr
FROM generate_series(1, 12000) AS g
JOIN recent_orders ro ON ro.rn = 1 + (g % 5000)
JOIN books b ON b.book_id = 1 + (g % 4);

COMMIT;