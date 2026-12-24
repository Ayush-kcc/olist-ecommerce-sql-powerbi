-- Olist e-commerce project: create the database, tables and load the CSV files (MySQL 8)
-- Before you run this:
--   1. Download the Olist dataset from Kaggle and put the 9 CSV files in one folder.
--   2. Run: SET GLOBAL local_infile = 1;  and set OPT_LOCAL_INFILE=1 in your Workbench connection.
--   3. Change 'C:/olist/data/' in the LOAD DATA lines if your folder is different.
-- Run the LOAD DATA commands one at a time, and only once each.
-- (The reviews table has no primary key, so loading it twice doubles every row.)

CREATE DATABASE olist CHARACTER SET utf8mb4;
USE olist;

CREATE TABLE customers (
  customer_id CHAR(32) PRIMARY KEY,
  customer_unique_id CHAR(32),
  customer_zip_code_prefix VARCHAR(10),
  customer_city VARCHAR(100),
  customer_state CHAR(2)
);

CREATE TABLE orders (
  order_id CHAR(32) PRIMARY KEY,
  customer_id CHAR(32),
  order_status VARCHAR(20),
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME NULL,
  order_delivered_carrier_date DATETIME NULL,
  order_delivered_customer_date DATETIME NULL,
  order_estimated_delivery_date DATETIME NULL
);

CREATE TABLE order_items (
  order_id CHAR(32),
  order_item_id INT,
  product_id CHAR(32),
  seller_id CHAR(32),
  shipping_limit_date DATETIME NULL,
  price DECIMAL(10,2),
  freight_value DECIMAL(10,2),
  PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE payments (
  order_id CHAR(32),
  payment_sequential INT,
  payment_type VARCHAR(20),
  payment_installments INT,
  payment_value DECIMAL(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE reviews (
  review_id CHAR(32),
  order_id CHAR(32),
  review_score INT,
  review_comment_title VARCHAR(255),
  review_comment_message TEXT,
  review_creation_date DATETIME NULL,
  review_answer_timestamp DATETIME NULL
);

CREATE TABLE products (
  product_id CHAR(32) PRIMARY KEY,
  product_category_name VARCHAR(100) NULL,
  product_name_lenght INT NULL,          -- the typo "lenght" is in the original dataset
  product_description_lenght INT NULL,
  product_photos_qty INT NULL,
  product_weight_g DECIMAL(10,2) NULL,
  product_length_cm DECIMAL(10,2) NULL,
  product_height_cm DECIMAL(10,2) NULL,
  product_width_cm DECIMAL(10,2) NULL
);

CREATE TABLE sellers (
  seller_id CHAR(32) PRIMARY KEY,
  seller_zip_code_prefix VARCHAR(10),
  seller_city VARCHAR(100),
  seller_state CHAR(2)
);

CREATE TABLE category_translation (
  product_category_name VARCHAR(100) PRIMARY KEY,
  product_category_name_english VARCHAR(100)
);

-- ---------- Load the data (one command at a time) ----------

LOAD DATA LOCAL INFILE 'C:/olist/data/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_category_name, @eng)
SET product_category_name_english = TRIM(TRAILING '\r' FROM @eng);

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(seller_id, seller_zip_code_prefix, seller_city, @state)
SET seller_state = TRIM(TRAILING '\r' FROM @state);

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, @state)
SET customer_state = TRIM(TRAILING '\r' FROM @state);

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_id, @cat, @namelen, @desclen, @photos, @weight, @length, @height, @width)
SET product_category_name = NULLIF(@cat,''),
    product_name_lenght = NULLIF(@namelen,''),
    product_description_lenght = NULLIF(@desclen,''),
    product_photos_qty = NULLIF(@photos,''),
    product_weight_g = NULLIF(@weight,''),
    product_length_cm = NULLIF(@length,''),
    product_height_cm = NULLIF(@height,''),
    product_width_cm = NULLIF(TRIM(TRAILING '\r' FROM @width),'');

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, @purchase, @approved, @carrier, @delivered, @estimated)
SET order_purchase_timestamp = NULLIF(@purchase,''),
    order_approved_at = NULLIF(@approved,''),
    order_delivered_carrier_date = NULLIF(@carrier,''),
    order_delivered_customer_date = NULLIF(@delivered,''),
    order_estimated_delivery_date = NULLIF(TRIM(TRAILING '\r' FROM @estimated),'');

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, @ship, price, @freight)
SET shipping_limit_date = NULLIF(@ship,''),
    freight_value = NULLIF(TRIM(TRAILING '\r' FROM @freight),'');

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, payment_sequential, payment_type, payment_installments, @value)
SET payment_value = NULLIF(TRIM(TRAILING '\r' FROM @value),'');

LOAD DATA LOCAL INFILE 'C:/olist/data/olist_order_reviews_dataset.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, @created, @answered)
SET review_comment_title = NULLIF(@title,''),
    review_comment_message = NULLIF(@message,''),
    review_creation_date = NULLIF(@created,''),
    review_answer_timestamp = NULLIF(TRIM(TRAILING '\r' FROM @answered),'');

-- ---------- Check: row counts (expected about: customers 99441, orders 99441, order_items 112650,
-- payments 103886, reviews 99223, products 32951, sellers 3095, category_translation 71) ----------
SELECT 'customers' AS tbl, COUNT(*) AS n FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;
