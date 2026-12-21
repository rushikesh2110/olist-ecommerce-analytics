CREATE DATABASE IF NOT EXISTS olist_db;
USE olist_db;

CREATE TABLE customers (
  customer_id VARCHAR(64) PRIMARY KEY,
  customer_unique_id VARCHAR(64),
  customer_zip_code_prefix CHAR(5),
  customer_city VARCHAR(120),
  customer_state CHAR(2)
);

CREATE TABLE sellers (
  seller_id VARCHAR(64) PRIMARY KEY,
  seller_zip_code_prefix CHAR(5),
  seller_city VARCHAR(120),
  seller_state CHAR(2)
);

CREATE TABLE category_translation (
  product_category_name VARCHAR(120) PRIMARY KEY,
  product_category_name_english VARCHAR(120)
);

CREATE TABLE products (
  product_id VARCHAR(64) PRIMARY KEY,
  product_category_name VARCHAR(120),
  product_name_length INT NULL,
  product_description_length INT NULL,
  product_photos_qty INT NULL,
  product_weight_g INT NULL,
  product_length_cm INT NULL,
  product_height_cm INT NULL,
  product_width_cm INT NULL
);

CREATE TABLE geolocation_zip_summary (
  geolocation_zip_code_prefix CHAR(5) PRIMARY KEY,
  geolocation_lat DECIMAL(9,6),
  geolocation_lng DECIMAL(9,6),
  geolocation_city VARCHAR(120),
  geolocation_state CHAR(2)
);

CREATE TABLE order_payments (
  order_id VARCHAR(64),
  payment_sequential INT,
  payment_type VARCHAR(32),
  payment_installments INT,
  payment_value DECIMAL(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
  review_id VARCHAR(64),
  order_id VARCHAR(64),
  review_score INT,
  review_comment_title TEXT NULL,
  review_comment_message TEXT NULL,
  review_creation_date DATETIME NULL,
  review_answer_timestamp DATETIME NULL,
  has_comment TINYINT,
  response_time_hours DECIMAL(10,2) NULL,
  PRIMARY KEY (review_id, order_id)
);

USE olist_db;

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(64) PRIMARY KEY,
    customer_id VARCHAR(64) NOT NULL,
    order_status VARCHAR(32) NULL,
    order_purchase_timestamp DATETIME NULL,
    order_approved_at DATETIME NULL,
    order_delivered_carrier_date DATETIME NULL,
    order_delivered_customer_date DATETIME NULL,
    order_estimated_delivery_date DATETIME NULL,
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_purchase (order_purchase_timestamp)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id VARCHAR(64) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(64) NOT NULL,
    seller_id VARCHAR(64) NOT NULL,
    shipping_limit_date DATETIME NULL,
    price DECIMAL(10,2) NULL,
    freight_value DECIMAL(10,2) NULL,
    PRIMARY KEY (order_id, order_item_id),
    INDEX idx_items_product (product_id),
    INDEX idx_items_seller (seller_id)
);








USE olist_db;
SELECT COUNT(*) FROM products;
-- Extra table ka exact naam dekh kar uska count bhi check karo









USE olist_db;

SELECT 'orders' AS tbl, COUNT(*) AS cnt FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_category_name_translation_clean', COUNT(*) FROM product_category_name_translation_clean
UNION ALL SELECT 'geolocation_zip_summary', COUNT(*) FROM geolocation_zip_summary;