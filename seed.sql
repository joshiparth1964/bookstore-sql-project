INSERT INTO authors (author_name, country) VALUES
    ('Arundhati Roy', 'India'),
    ('James Clear', 'USA'),
    ('Haruki Murakami', 'Japan'),
    ('Ruskin Bond', 'India');

INSERT INTO books (title, author_id, genre, price_inr) VALUES
    ('The God of Small Things', 1, 'Fiction', 499),
    ('Atomic Habits', 2, 'Self-Help', 599),
    ('Kafka on the Shore', 3, 'Fiction', 650),
    ('The Room on the Roof', 4, 'Classic', 350);

INSERT INTO orders (customer_name, order_status, ordered_at) VALUES
    ('Ananya Rao', 'paid', '2026-10-05 11:20:00'),
    ('Rohan Deshmukh', 'paid', '2026-10-18 16:45:00'),
    ('Meera Nair', 'canceled', '2026-11-02 10:10:00'),
    ('Kabir Verma', 'paid', '2026-11-15 19:05:00'),
    ('Ananya Rao', 'paid', '2026-12-01 14:30:00');

INSERT INTO order_items (order_id, book_id, quantity, line_total_inr) VALUES
    (1, 2, 1, 599),
    (1, 4, 2, 700),
    (2, 1, 1, 499),
    (2, 3, 1, 650),
    (4, 2, 2, 1198),
    (5, 3, 1, 650);