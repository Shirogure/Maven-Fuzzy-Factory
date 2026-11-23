USE toy_store;

TRUNCATE TABLE products;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv'
INTO TABLE products                      
FIELDS TERMINATED BY ','                 
OPTIONALLY ENCLOSED BY '"'               
LINES TERMINATED BY '\r\n'               
IGNORE 1 LINES;                         

select * from products;
-- ---------------------------------------------------------------------
-- 2) orders
-- ---------------------------------------------------------------------
TRUNCATE TABLE orders;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

select * from orders;
-- ---------------------------------------------------------------------
-- 3) order_items
-- ---------------------------------------------------------------------
TRUNCATE TABLE order_items;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

select * from order_items;
-- ---------------------------------------------------------------------
-- 4) order_item_refunds
-- ---------------------------------------------------------------------
TRUNCATE TABLE order_item_refunds;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_item_refunds.csv'
INTO TABLE order_item_refunds
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

select * from order_item_refunds;
-- ---------------------------------------------------------------------
-- 5) website_sessions
-- ---------------------------------------------------------------------
TRUNCATE TABLE website_sessions;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/website_sessions.csv'
INTO TABLE website_sessions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(website_session_id, created_at, user_id, is_repeat_session,
 @utm_source, @utm_campaign, @utm_content, device_type, @http_referer)
SET utm_source   = NULLIF(@utm_source,   'NULL'),
    utm_campaign = NULLIF(@utm_campaign, 'NULL'),
    utm_content  = NULLIF(@utm_content,  'NULL'),
    http_referer = NULLIF(@http_referer, 'NULL');

select * from website_sessions;
-- ---------------------------------------------------------------------
-- 6) website_pageviews
-- ---------------------------------------------------------------------
TRUNCATE TABLE website_pageviews;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/website_pageviews.csv'
INTO TABLE website_pageviews
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

select * from website_pageviews;

-- testare 1 (numar de randuri)
SELECT 'products'           AS tabel, 4       AS asteptat, COUNT(*) AS incarcat, COUNT(*) = 4       AS ok FROM products
UNION ALL
SELECT 'orders',                      32313,              COUNT(*),               COUNT(*) = 32313         FROM orders
UNION ALL
SELECT 'order_items',                 40025,              COUNT(*),               COUNT(*) = 40025         FROM order_items
UNION ALL
SELECT 'order_item_refunds',          1731,               COUNT(*),               COUNT(*) = 1731          FROM order_item_refunds
UNION ALL
SELECT 'website_sessions',            472871,             COUNT(*),               COUNT(*) = 472871        FROM website_sessions
UNION ALL
SELECT 'website_pageviews',           1188124,            COUNT(*),               COUNT(*) = 1188124       FROM website_pageviews;

-- testare 2 (valori lipsa)
SELECT 'utm_source'   AS coloana, SUM(utm_source   IS NULL) AS null_real, SUM(utm_source   = 'NULL') AS null_text, SUM(utm_source   = '') AS goale FROM website_sessions
UNION ALL
SELECT 'utm_campaign',            SUM(utm_campaign IS NULL),               SUM(utm_campaign = 'NULL'),               SUM(utm_campaign = '')         FROM website_sessions
UNION ALL
SELECT 'utm_content',             SUM(utm_content  IS NULL),               SUM(utm_content  = 'NULL'),               SUM(utm_content  = '')         FROM website_sessions
UNION ALL
SELECT 'http_referer',            SUM(http_referer IS NULL),               SUM(http_referer = 'NULL'),               SUM(http_referer = '')         FROM website_sessions;
