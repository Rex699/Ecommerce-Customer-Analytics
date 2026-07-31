-- ============================================================
-- E-commerce Customer Analytics — Schema
-- Compatible with PostgreSQL / MySQL (minor type tweaks noted)
-- ============================================================

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS marketing;
DROP TABLE IF EXISTS customers;

-- ------------------------------------------------------------
-- CUSTOMERS
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id           VARCHAR(15)   PRIMARY KEY,
    gender                VARCHAR(10),
    age                   INT,
    city                  VARCHAR(50),
    state                 VARCHAR(50),
    country               VARCHAR(50),
    signup_date           DATE,
    customer_segment      VARCHAR(20),   -- Premium / Regular / Budget
    acquisition_channel    VARCHAR(30),   -- Email / Social Media / Organic Search / Paid Ads / Referral / Direct
    loyalty_status        VARCHAR(20)    -- Bronze / Silver / Gold / Platinum
);

-- ------------------------------------------------------------
-- ORDERS
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id              VARCHAR(15)   PRIMARY KEY,
    customer_id           VARCHAR(15)   REFERENCES customers(customer_id),
    order_date             DATE,
    product_id             VARCHAR(20),
    category               VARCHAR(50),
    brand                  VARCHAR(50),
    quantity               INT,
    unit_price             DECIMAL(10,2),
    discount               DECIMAL(4,2),   -- fraction, e.g. 0.15 = 15%
    shipping_cost          DECIMAL(10,2),
    payment_method         VARCHAR(30),
    order_status           VARCHAR(20),    -- Delivered / Cancelled / Returned / Processing
    delivery_time_days     INT,
    rating                 DECIMAL(3,1),   -- NULL if not delivered
    return_status          VARCHAR(20)     -- Returned / Not Returned
);

-- ------------------------------------------------------------
-- MARKETING
-- ------------------------------------------------------------
CREATE TABLE marketing (
    campaign_id            VARCHAR(15)   PRIMARY KEY,
    campaign_name          VARCHAR(100),
    channel                VARCHAR(30),
    campaign_cost          DECIMAL(12,2),
    clicks                 INT,
    impressions            INT,
    conversions            INT
);

-- ------------------------------------------------------------
-- HELPFUL INDEXES
-- ------------------------------------------------------------
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_date  ON orders(order_date);
CREATE INDEX idx_orders_category    ON orders(category);
CREATE INDEX idx_customers_segment  ON customers(customer_segment);
CREATE INDEX idx_customers_channel  ON customers(acquisition_channel);

-- ------------------------------------------------------------
-- DERIVED HELPER VIEW: net revenue per order line
-- net_revenue = (quantity * unit_price * (1 - discount)) - shipping_cost
-- Only counts orders that were actually fulfilled (excludes cancelled)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_order_revenue AS
SELECT
    o.*,
    ROUND((o.quantity * o.unit_price * (1 - o.discount)), 2)               AS gross_revenue,
    ROUND((o.quantity * o.unit_price * (1 - o.discount)) - o.shipping_cost, 2) AS net_revenue
FROM orders o
WHERE o.order_status <> 'Cancelled';
