# Bookstore SQL Analytics Project

A PostgreSQL project modeling authors, books, orders, and order line items with revenue and ranking queries.

## How to Run
1. Create the database: `createdb bookstore_db`
2. Load schema: `psql -d bookstore_db -f schema.sql`
3. Load sample data: `psql -d bookstore_db -f seed.sql`
4. Run queries: `psql -d bookstore_db -f queries.sql`
