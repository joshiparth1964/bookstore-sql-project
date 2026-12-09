DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS authors CASCADE;

CREATE TABLE authors (
    author_id    SERIAL PRIMARY KEY,
    author_name  TEXT NOT NULL,
    country      TEXT NOT NULL
);

CREATE TABLE books (
    book_id      SERIAL PRIMARY KEY,
    title        TEXT NOT NULL,
    author_id    INT NOT NULL REFERENCES authors(author_id),
    genre        TEXT NOT NULL,
    price_inr    INT NOT NULL CHECK (price_inr > 0)
);

CREATE TABLE orders (
    order_id       SERIAL PRIMARY KEY,
    customer_name  TEXT NOT NULL,
    order_status   TEXT NOT NULL CHECK (order_status IN ('paid', 'pending', 'canceled')),
    ordered_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    item_id         SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    book_id         INT NOT NULL REFERENCES books(book_id),
    quantity        INT NOT NULL CHECK (quantity > 0),
    line_total_inr  INT NOT NULL CHECK (line_total_inr > 0)
);