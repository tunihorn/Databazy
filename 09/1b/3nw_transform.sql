\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.sdim_country (
    idsdim_country INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.sdim_city (
    idsdim_city INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.sdim_supplier (
    idsdim_supplier INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL,
    contact_name VARCHAR(45),
    city VARCHAR(45),
    country VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS gold.sdim_category (
    idsdim_category INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.sdim_month (
    idsdim_month INT PRIMARY KEY,
    month INT NOT NULL,
    month_name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.sdim_quarter (
    idsdim_quarter INT PRIMARY KEY,
    quarter INT NOT NULL,
    quarter_name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_daypart (
    iddim_daypart INT PRIMARY KEY,
    part_of_the_day VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.sdim_hour (
    idsdim_hour INT PRIMARY KEY,
    hour INT NOT NULL,
    hour_12 INT NOT NULL,
    am_pm VARCHAR(45) NOT NULL
);

-- Hlavné dimenzie
CREATE TABLE IF NOT EXISTS gold.dim_customers (
    iddim_customers INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL,
    contact_name VARCHAR(45),
    address VARCHAR(100),
    sdim_country_idsdim_country INT NOT NULL REFERENCES gold.sdim_country(idsdim_country),
    sdim_city_idsdim_city INT NOT NULL REFERENCES gold.sdim_city(idsdim_city)
);

CREATE TABLE IF NOT EXISTS gold.dim_shipper (
    iddim_shipper INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_employee (
    iddim_employee INT PRIMARY KEY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    birthdate DATE
);

CREATE TABLE IF NOT EXISTS gold.dim_product (
    iddim_product INT PRIMARY KEY,
    name VARCHAR(45) NOT NULL,
    unit VARCHAR(45),
    sdim_supplier_idsdim_supplier INT NOT NULL REFERENCES gold.sdim_supplier(idsdim_supplier),
    sdim_category_idsdim_category INT NOT NULL REFERENCES gold.sdim_category(idsdim_category)
);

CREATE TABLE IF NOT EXISTS gold.dim_date (
    iddim_date INT PRIMARY KEY,
    day INT NOT NULL,
    weekday INT NOT NULL,
    year INT NOT NULL,
    week INT NOT NULL,
    sdim_month_idsdim_month INT NOT NULL REFERENCES gold.sdim_month(idsdim_month),
    sdim_quarter_idsdim_quarter INT NOT NULL REFERENCES gold.sdim_quarter(idsdim_quarter)
);

CREATE TABLE IF NOT EXISTS gold.dim_time (
    iddim_time INT PRIMARY KEY,
    seconds INT NOT NULL,
    minutes INT NOT NULL,
    dim_daypart_iddim_daypart INT NOT NULL REFERENCES gold.dim_daypart(iddim_daypart),
    dim_hour_iddim_hour INT NOT NULL REFERENCES gold.sdim_hour(idsdim_hour)
);

-- Faktová tabuľka
CREATE TABLE IF NOT EXISTS gold.fact_orders (
    idfact_orders INT PRIMARY KEY,
    quantity INT NOT NULL,
    product_price NUMERIC(10,2) NOT NULL,
    sales_amount NUMERIC(12,2) NOT NULL,
    dim_customers_iddim_customers INT NOT NULL REFERENCES gold.dim_customers(iddim_customers),
    dim_shipper_iddim_shipper INT NOT NULL REFERENCES gold.dim_shipper(iddim_shipper),
    dim_employee_iddim_employee INT NOT NULL REFERENCES gold.dim_employee(iddim_employee),
    dim_date_iddim_date INT NOT NULL REFERENCES gold.dim_date(iddim_date),
    dim_product_iddim_product INT NOT NULL REFERENCES gold.dim_product(iddim_product),
    dim_time_iddim_time INT NOT NULL REFERENCES gold.dim_time(iddim_time)
);

CREATE INDEX IF NOT EXISTS idx_fact_orders_customer ON gold.fact_orders(dim_customers_iddim_customers);
CREATE INDEX IF NOT EXISTS idx_fact_orders_shipper ON gold.fact_orders(dim_shipper_iddim_shipper);
CREATE INDEX IF NOT EXISTS idx_fact_orders_employee ON gold.fact_orders(dim_employee_iddim_employee);
CREATE INDEX IF NOT EXISTS idx_fact_orders_date ON gold.fact_orders(dim_date_iddim_date);
CREATE INDEX IF NOT EXISTS idx_fact_orders_product ON gold.fact_orders(dim_product_iddim_product);
CREATE INDEX IF NOT EXISTS idx_fact_orders_time ON gold.fact_orders(dim_time_iddim_time);

BEGIN;

TRUNCATE TABLE
    gold.fact_orders,
    gold.dim_customers,
    gold.dim_shipper,
    gold.dim_employee,
    gold.dim_product,
    gold.dim_date,
    gold.dim_time,
    gold.sdim_country,
    gold.sdim_city,
    gold.sdim_supplier,
    gold.sdim_category,
    gold.sdim_month,
    gold.sdim_quarter,
    gold.dim_daypart,
    gold.sdim_hour;

-- 1. Naplnenie sub-dimenzií
INSERT INTO gold.sdim_country (idsdim_country, name)
SELECT
    ROW_NUMBER() OVER (ORDER BY country) AS idsdim_country,
    country
FROM (SELECT DISTINCT country FROM silver.stg_customers WHERE country IS NOT NULL) c;

INSERT INTO gold.sdim_city (idsdim_city, name)
SELECT
    ROW_NUMBER() OVER (ORDER BY city) AS idsdim_city,
    city
FROM (SELECT DISTINCT city FROM silver.stg_customers WHERE city IS NOT NULL) c;

INSERT INTO gold.sdim_supplier (idsdim_supplier, name, contact_name, city, country)
SELECT
    supplier_id,
    supplier_name,
    contact_name,
    city,
    country
FROM silver.stg_suppliers
ORDER BY supplier_id;

INSERT INTO gold.sdim_category (idsdim_category, name)
SELECT
    category_id,
    category_name
FROM silver.stg_categories
ORDER BY category_id;

INSERT INTO gold.sdim_month (idsdim_month, month, month_name)
SELECT
    m AS idsdim_month,
    m AS month,
    TRIM(TO_CHAR(MAKE_DATE(2000, m, 1), 'Month')) AS month_name
FROM GENERATE_SERIES(1, 12) AS gs(m);

INSERT INTO gold.sdim_quarter (idsdim_quarter, quarter, quarter_name)
VALUES
    (1, 1, 'Q1'),
    (2, 2, 'Q2'),
    (3, 3, 'Q3'),
    (4, 4, 'Q4');

INSERT INTO gold.dim_daypart (iddim_daypart, part_of_the_day)
VALUES
    (1, 'night'),
    (2, 'morning'),
    (3, 'afternoon'),
    (4, 'evening');

INSERT INTO gold.sdim_hour (idsdim_hour, hour, hour_12, am_pm)
SELECT
    h AS idsdim_hour,
    h AS hour,
    CASE WHEN h % 12 = 0 THEN 12 ELSE h % 12 END AS hour_12,
    CASE WHEN h < 12 THEN 'AM' ELSE 'PM' END AS am_pm
FROM GENERATE_SERIES(0, 23) AS gs(h);

-- 2. Naplnenie hlavných dimenzií
INSERT INTO gold.dim_customers (iddim_customers, name, contact_name, address, sdim_country_idsdim_country, sdim_city_idsdim_city)
SELECT
    c.customer_id,
    c.customer_name,
    c.contact_name,
    c.address,
    co.idsdim_country,
    ci.idsdim_city
FROM silver.stg_customers c
JOIN gold.sdim_country co ON co.name = c.country
JOIN gold.sdim_city ci ON ci.name = c.city
ORDER BY c.customer_id;

INSERT INTO gold.dim_shipper (iddim_shipper, name)
SELECT
    shipper_id,
    shipper_name
FROM silver.stg_shippers
ORDER BY shipper_id;

INSERT INTO gold.dim_employee (iddim_employee, first_name, last_name, birthdate)
SELECT
    employee_id,
    first_name,
    last_name,
    birth_date
FROM silver.stg_employees
ORDER BY employee_id;

INSERT INTO gold.dim_product (iddim_product, name, unit, sdim_supplier_idsdim_supplier, sdim_category_idsdim_category)
SELECT
    product_id,
    product_name,
    unit,
    supplier_id,
    category_id
FROM silver.stg_products
ORDER BY product_id;

INSERT INTO gold.dim_date (iddim_date, day, weekday, year, week, sdim_month_idsdim_month, sdim_quarter_idsdim_quarter)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS iddim_date,
    EXTRACT(DAY FROM d)::INT AS day,
    EXTRACT(ISODOW FROM d)::INT AS weekday,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(WEEK FROM d)::INT AS week,
    EXTRACT(MONTH FROM d)::INT AS sdim_month_idsdim_month,
    EXTRACT(QUARTER FROM d)::INT AS sdim_quarter_idsdim_quarter
FROM GENERATE_SERIES(
    (SELECT MIN(order_date)::DATE FROM silver.stg_orders),
    (SELECT MAX(order_date)::DATE FROM silver.stg_orders),
    INTERVAL '1 day'
) AS gs(d);

INSERT INTO gold.dim_time (iddim_time, seconds, minutes, dim_daypart_iddim_daypart, dim_hour_iddim_hour)
SELECT
    TO_CHAR(MAKE_INTERVAL(secs => sec), 'HH24MISS')::INT AS iddim_time,
    sec % 60 AS seconds,
    (sec / 60) % 60 AS minutes,
    CASE
        WHEN sec / 3600 BETWEEN 5 AND 11 THEN 2
        WHEN sec / 3600 BETWEEN 12 AND 17 THEN 3
        WHEN sec / 3600 BETWEEN 18 AND 21 THEN 4
        ELSE 1
    END AS dim_daypart_iddim_daypart,
    sec / 3600 AS dim_hour_iddim_hour
FROM GENERATE_SERIES(0, 86399) AS gs(sec);

-- 3. Naplnenie faktovej tabuľky
INSERT INTO gold.fact_orders (
    idfact_orders,
    quantity,
    product_price,
    sales_amount,
    dim_customers_iddim_customers,
    dim_shipper_iddim_shipper,
    dim_employee_iddim_employee,
    dim_date_iddim_date,
    dim_product_iddim_product,
    dim_time_iddim_time
)
SELECT
    od.order_detail_id AS idfact_orders,
    od.quantity,
    p.price AS product_price,
    (od.quantity * p.price)::NUMERIC(12,2) AS sales_amount,
    o.customer_id AS dim_customers_iddim_customers,
    o.shipper_id AS dim_shipper_iddim_shipper,
    o.employee_id AS dim_employee_iddim_employee,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT AS dim_date_iddim_date,
    od.product_id AS dim_product_iddim_product,
    TO_CHAR(o.order_date, 'HH24MISS')::INT AS dim_time_iddim_time
FROM silver.stg_orderdetails od
JOIN silver.stg_orders o ON o.order_id = od.order_id
JOIN silver.stg_products p ON p.product_id = od.product_id
ORDER BY od.order_detail_id;

COMMIT;