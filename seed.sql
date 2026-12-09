INSERT INTO customers (full_name, email, city, joined_at) VALUES
    ('Ananya Rao', 'ananya.rao@example.com', 'Pune', '2026-09-15 10:00:00'),
    ('Rohan Deshmukh', 'rohan.d@example.com', 'Mumbai', '2026-10-01 12:30:00'),
    ('Meera Nair', 'meera.nair@example.com', 'Bengaluru', '2026-10-20 09:15:00'),
    ('Kabir Verma', 'kabir.verma@example.com', 'Hyderabad', '2026-11-01 15:45:00');

INSERT INTO authors (author_name, country) VALUES
    ('Arundhati Roy', 'India'),
    ('James Clear', 'USA'),
    ('Haruki Murakami', 'Japan'),
    ('Ruskin Bond', 'India');

INSERT INTO books (title, author_id, genre, price_inr, stock_qty) VALUES
    ('The God of Small Things', 1, 'Fiction', 499, 25),
    ('Atomic Habits', 2, 'Self-Help', 599, 40),
    ('Kafka on the Shore', 3, 'Fiction', 650, 15),
    ('The Room on the Roof', 4, 'Classic', 350, 30);

INSERT INTO orders (customer_id, order_status, ordered_at) VALUES
    (1, 'paid', '2026-10-05 11:20:00'),
    (2, 'paid', '2026-10-18 16:45:00'),
    (3, 'canceled', '2026-11-02 10:10:00'),
    (4, 'paid', '2026-11-15 19:05:00'),
    (1, 'paid', '2026-12-01 14:30:00');

INSERT INTO order_items (order_id, book_id, quantity, line_total_inr) VALUES
    (1, 2, 1, 599),
    (1, 4, 2, 700),
    (2, 1, 1, 499),
    (2, 3, 1, 650),
    (4, 2, 2, 1198),
    (5, 3, 1, 650);