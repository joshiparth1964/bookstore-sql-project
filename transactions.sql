-- 1. Function that deducts stock when an order item is inserted
CREATE OR REPLACE FUNCTION deduct_book_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE books
    SET stock_qty = stock_qty - NEW.quantity
    WHERE book_id = NEW.book_id
      AND stock_qty >= NEW.quantity;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Insufficient stock for book_id % (requested %)', NEW.book_id, NEW.quantity;
    END IF;

    RETURN NEW;
END;
$$;

-- 2. Trigger attached to order_items
DROP TRIGGER IF EXISTS trg_deduct_book_stock ON order_items;

CREATE TRIGGER trg_deduct_book_stock
BEFORE INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION deduct_book_stock();

-- 3. Sample transactional checkout (creates a paid order and adds an item)
BEGIN;

INSERT INTO orders (customer_id, order_status, ordered_at)
VALUES (1, 'paid', CURRENT_TIMESTAMP);

INSERT INTO order_items (order_id, book_id, quantity, line_total_inr)
SELECT currval(pg_get_serial_sequence('orders', 'order_id')), 1, 2, 998;

COMMIT;