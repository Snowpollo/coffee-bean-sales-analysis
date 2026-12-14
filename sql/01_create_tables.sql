-- Coffee Bean Sales Analysis: database schema
-- Three tables: customers and products (lookups), orders (one row per order line)

CREATE TABLE customers (
    customer_id    VARCHAR(20) PRIMARY KEY,
    customer_name  VARCHAR(100) NOT NULL,
    email          VARCHAR(150),
    phone_number   VARCHAR(30),
    address_line_1 VARCHAR(200),
    city           VARCHAR(100),
    country        VARCHAR(50) NOT NULL,
    postcode       VARCHAR(10),
    loyalty_card   BOOLEAN NOT NULL
);

CREATE TABLE products (
    product_id      VARCHAR(20) PRIMARY KEY,
    coffee_type     VARCHAR(20) NOT NULL,
    roast_type      VARCHAR(20) NOT NULL,
    size_kg         NUMERIC(3,1) NOT NULL,
    unit_price      NUMERIC(8,3) NOT NULL,
    price_per_100g  NUMERIC(8,4),
    profit_per_unit NUMERIC(8,5)
);

-- order_id is not unique (957 orders across 1,000 lines), and order_id + product_id
-- is not unique either (one order repeats a product), so a surrogate key is used
CREATE TABLE orders (
    order_line_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id      VARCHAR(20) NOT NULL,
    order_date    DATE NOT NULL,
    customer_id   VARCHAR(20) NOT NULL REFERENCES customers(customer_id),
    product_id    VARCHAR(20) NOT NULL REFERENCES products(product_id),
    quantity      INT NOT NULL CHECK (quantity > 0)
);