/* 
   STEP 1: CREATE DATABASE
 */
CREATE DATABASE IF NOT EXISTS workshop;

/* 
   STEP 2: DROP AND RECREATE RAW CUSTOMER TABLE
   This table stores raw retail transaction data.
   */
DROP TABLE IF EXISTS workshop.customer_retail_data;

CREATE TABLE workshop.customer_retail_data (
    order_id INT,
    customer_id BIGINT,
    order_date DATE,

    category VARCHAR(100),
    item_purchased VARCHAR(255),

    payment_mode VARCHAR(50),
    store_type VARCHAR(50),
    coupon_applied VARCHAR(50)
);


/*
   STEP 3: ENABLE LOCAL FILE IMPORT
   Required to load CSV from local machine using MySQL.
*/
SET GLOBAL local_infile = 1;


/* 
   STEP 4: LOAD CSV DATA INTO RAW TABLE
   NOTE:
   - Update file path if your CSV is in a different location
   - @order_date is first loaded as text, then converted to DATE
 */
LOAD DATA LOCAL INFILE 'customer.csv'
INTO TABLE workshop.customer_retail_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
  order_id,
  customer_id,
  @order_date,
  category,
  item_purchased,
  payment_mode,
  store_type,
  coupon_applied
)
SET order_date = STR_TO_DATE(@order_date, '%Y-%m-%d');