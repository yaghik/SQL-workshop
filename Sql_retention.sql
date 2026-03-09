/* 
   PROJECT: Customer Retention Analysis for Retail Data
   DATABASE: workshop
   TABLES:
     - customer_retail_data
     - retention_output_New

   PURPOSE:
   1. Identify each customer's first-ever purchase
   2. Identify each customer's first purchase in 2023
   3. Classify customers as New or Existing in 2023
   4. Build month-wise retention flags (M1 to M12)
   5. Store enriched retention output for analysis/dashboarding
   */



/* 
   STEP 1: DROP AND RECREATE OUTPUT TABLE
   This table stores transaction-level rows enriched with:
   - first-ever purchase details
   - first 2023 purchase details
   - customer type (New / Existing)
   - month-wise retention flags M1 to M12
*/
DROP TABLE IF EXISTS workshop.retention_output_New;

CREATE TABLE workshop.retention_output_New (
  customer_id BIGINT,
  order_date DATE,
  user_tag VARCHAR(20),

  first_ever_purchase DATE,
  first_purchase_2023 DATE,

  first_category_2023 VARCHAR(100),
  first_item_purchased_2023 VARCHAR(255),
  first_payment_mode_2023 VARCHAR(50),
  first_store_type_2023 VARCHAR(50),
  first_coupon_applied_2023 VARCHAR(50),

  category VARCHAR(100),
  item_purchased VARCHAR(255),
  payment_mode VARCHAR(50),
  store_type VARCHAR(50),
  coupon_applied VARCHAR(50),

  m1 TINYINT,
  m2 TINYINT,
  m3 TINYINT,
  m4 TINYINT,
  m5 TINYINT,
  m6 TINYINT,
  m7 TINYINT,
  m8 TINYINT,
  m9 TINYINT,
  m10 TINYINT,
  m11 TINYINT,
  m12 TINYINT
);


/* 
   STEP 2: POPULATE OUTPUT TABLE USING CTEs
   LOGIC OVERVIEW:
   - orders_2023: only keep transactions from 2023
   - first_ever_txn: earliest transaction in full history
   - first_txn_2023: first transaction in 2023
   - first_txn_2023_details: captures details of first 2023 order
   - activity: calculates retention month number relative to first 2023 order
   - retention_flags: pivots activity into M1 to M12 binary flags
  */
INSERT INTO workshop.retention_output_New
WITH

/* 
   CTE 1: Filter only 2023 transactions
 */
orders_2023 AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        category,
        item_purchased,
        payment_mode,
        store_type,
        coupon_applied
    FROM workshop.customer_retail_data
    WHERE YEAR(order_date) = 2023
),

/* 
   CTE 2: Find each customer's first-ever purchase date
   across all available years in the dataset
*/
first_ever_txn AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_ever_purchase
    FROM workshop.customer_retail_data
    GROUP BY customer_id
),

/* 
   CTE 3: Find each customer's first purchase in 2023
*/
first_txn_2023 AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_purchase_2023
    FROM orders_2023
    GROUP BY customer_id
),

/* 
   CTE 4: Capture the exact transaction details of the
   first purchase in 2023.

   Why ROW_NUMBER()?
   If a customer has multiple orders on the same earliest date,
   ordering by order_date + order_id ensures only one row is picked.
*/
first_txn_2023_details AS (
    SELECT
        customer_id,
        first_purchase_2023,
        first_category_2023,
        first_item_purchased_2023,
        first_payment_mode_2023,
        first_store_type_2023,
        first_coupon_applied_2023
    FROM (
        SELECT
            o.customer_id,
            o.order_date AS first_purchase_2023,
            o.category AS first_category_2023,
            o.item_purchased AS first_item_purchased_2023,
            o.payment_mode AS first_payment_mode_2023,
            o.store_type AS first_store_type_2023,
            o.coupon_applied AS first_coupon_applied_2023,
            ROW_NUMBER() OVER (
                PARTITION BY o.customer_id
                ORDER BY o.order_date, o.order_id
            ) AS rn
        FROM orders_2023 o
    ) x
    WHERE rn = 1
),

/* 
   CTE 5: Calculate activity month relative to the customer's
   first purchase in 2023.

   Example:
   - First purchase in Jan 2023 -> Jan = M1, Feb = M2, Mar = M3
   - First purchase in Apr 2023 -> Apr = M1, May = M2, etc.

   Only month differences from 0 to 11 are retained,
   which maps to M1 through M12.
   */
activity AS (
    SELECT
        o.customer_id,
        TIMESTAMPDIFF(
            MONTH,
            DATE_FORMAT(f.first_purchase_2023, '%Y-%m-01'),
            DATE_FORMAT(o.order_date, '%Y-%m-01')
        ) + 1 AS month_number
    FROM orders_2023 o
    JOIN first_txn_2023 f
        ON o.customer_id = f.customer_id
    WHERE TIMESTAMPDIFF(
              MONTH,
              DATE_FORMAT(f.first_purchase_2023, '%Y-%m-01'),
              DATE_FORMAT(o.order_date, '%Y-%m-01')
          ) BETWEEN 0 AND 11
),

/* 
   CTE 6: Convert customer activity into binary retention flags

   M1 = customer purchased in first month of lifecycle
   M2 = customer purchased in second month of lifecycle
   ...
   M12 = customer purchased in twelfth month of lifecycle
    */
retention_flags AS (
    SELECT
        customer_id,
        MAX(CASE WHEN month_number = 1  THEN 1 ELSE 0 END) AS m1,
        MAX(CASE WHEN month_number = 2  THEN 1 ELSE 0 END) AS m2,
        MAX(CASE WHEN month_number = 3  THEN 1 ELSE 0 END) AS m3,
        MAX(CASE WHEN month_number = 4  THEN 1 ELSE 0 END) AS m4,
        MAX(CASE WHEN month_number = 5  THEN 1 ELSE 0 END) AS m5,
        MAX(CASE WHEN month_number = 6  THEN 1 ELSE 0 END) AS m6,
        MAX(CASE WHEN month_number = 7  THEN 1 ELSE 0 END) AS m7,
        MAX(CASE WHEN month_number = 8  THEN 1 ELSE 0 END) AS m8,
        MAX(CASE WHEN month_number = 9  THEN 1 ELSE 0 END) AS m9,
        MAX(CASE WHEN month_number = 10 THEN 1 ELSE 0 END) AS m10,
        MAX(CASE WHEN month_number = 11 THEN 1 ELSE 0 END) AS m11,
        MAX(CASE WHEN month_number = 12 THEN 1 ELSE 0 END) AS m12
    FROM activity
    GROUP BY customer_id
)

/* 
   FINAL SELECT:
   Enrich every 2023 transaction with:
   - customer lifecycle tag
   - first-ever purchase
   - first 2023 purchase attributes
   - transaction details
   - retention flags
    */
SELECT
    o.customer_id,
    o.order_date,

    CASE
        WHEN YEAR(fe.first_ever_purchase) = 2023 THEN 'New'
        ELSE 'Existing'
    END AS user_tag,

    fe.first_ever_purchase,
    f23.first_purchase_2023,

    f23.first_category_2023,
    f23.first_item_purchased_2023,
    f23.first_payment_mode_2023,
    f23.first_store_type_2023,
    f23.first_coupon_applied_2023,

    o.category,
    o.item_purchased,
    o.payment_mode,
    o.store_type,
    o.coupon_applied,

    r.m1, r.m2, r.m3, r.m4, r.m5, r.m6,
    r.m7, r.m8, r.m9, r.m10, r.m11, r.m12

FROM orders_2023 o
JOIN first_ever_txn fe
    ON o.customer_id = fe.customer_id
JOIN first_txn_2023_details f23
    ON o.customer_id = f23.customer_id
LEFT JOIN retention_flags r
    ON o.customer_id = r.customer_id;