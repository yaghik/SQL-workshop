# Customer Retention Analysis using SQL

## Project Overview

This project performs **customer retention analysis on retail transaction data using SQL**. The main objective is to identify whether customers acquired in **2023 continue purchasing in subsequent months** and to classify them as **New** or **Existing** customers.

The final output creates a **transaction-level retention table** enriched with:

- customer type (`New` / `Existing`)
- first-ever purchase date
- first purchase in 2023
- first purchase attributes in 2023
- retention flags from `M1` to `M12`

This output can be used for:

- cohort analysis
- retention dashboards
- coupon effectiveness analysis
- category-wise stickiness analysis
- new vs existing customer behavior comparison

---

# Project Structure

The project contains two SQL scripts:
- Sql_data_insertion.sql
- Sql_retention.sql
- customer.csv



### 1. Sql_data_insertion.sql

This file is responsible for **creating the database and loading the raw CSV dataset into MySQL**.

It performs the following steps:

- Creates the database `workshop`
- Creates the raw table `customer_retail_data`
- Enables local CSV import
- Loads `customer.csv` into the table
- Converts `order_date` into proper SQL `DATE` format

Table created: workshop.customer_retail_data



This table stores **raw retail transaction data**.

---

### 2. Sql_retention.sql

This file performs the **retention analysis logic**.

It performs the following tasks:

- Creates the output table `retention_output_New`
- Identifies the first-ever purchase of each customer
- Identifies the first purchase in 2023
- Classifies customers as **New or Existing**
- Calculates **customer lifecycle months**
- Generates **retention flags M1–M12**
- Stores enriched results in the final output table

Table created: workshop.retention_output_New


This table is used for **retention analysis and business insights**.

---

# Dataset Fields

The raw CSV contains the following columns:

- `order_id` → unique order identifier  
- `customer_id` → unique customer identifier  
- `order_date` → purchase date  
- `category` → product category  
- `item_purchased` → item name  
- `payment_mode` → payment method used  
- `store_type` → purchase channel or store format  
- `coupon_applied` → whether a coupon was applied  

---

# Database Objects Created

### 1. workshop.customer_retail_data

This is the **raw transaction table loaded from the CSV file**.

It stores the original retail transactions.

---

### 2. workshop.retention_output_New

This is the **final output table containing retention-ready customer transaction data**.

The table includes enriched information such as:

- first purchase details
- customer lifecycle classification
- monthly retention indicators

---

# Business Logic

### 1. 2023 transaction filtering

Only transactions from the **year 2023** are used for cohort and retention tracking.

---

### 2. First-ever purchase

For each customer, the **earliest order date across the full dataset** is identified.

This determines whether the customer is **new or returning**.

---

### 3. First purchase in 2023

For each customer who purchased in 2023, the **earliest transaction in 2023** is identified.

This acts as the **starting point of the retention lifecycle**.

---

### 4. New vs Existing customer tagging

Customers are classified as:

- **New** → if their first-ever purchase happened in **2023**
- **Existing** → if they had purchased **before 2023**

---

### 5. Retention month logic

Retention is measured relative to the **customer’s first purchase in 2023**.

Lifecycle retention flags:

- `M1` = active in the first month of lifecycle
- `M2` = active in the second month
- `M3` = active in the third month
- ...
- `M12` = active in the twelfth month

Example:

If a customer’s first 2023 purchase is in **March 2023**:

- March = M1
- April = M2
- May =   M3



This is called **lifecycle retention**, not **calendar month retention**.

---

# Output Table Columns

### Customer identity and timeline

- `customer_id`
- `order_date`
- `user_tag`
- `first_ever_purchase`
- `first_purchase_2023`

### First purchase attributes in 2023

- `first_category_2023`
- `first_item_purchased_2023`
- `first_payment_mode_2023`
- `first_store_type_2023`
- `first_coupon_applied_2023`

### Current transaction attributes

- `category`
- `item_purchased`
- `payment_mode`
- `store_type`
- `coupon_applied`

### Retention flags

- `m1` to `m12`

Each retention field is binary:
- 1 = customer was active in that lifecycle month
- 0 = customer was not active in that lifecycle month



---

# SQL Workflow

### Step 1 — Create database

Creates the `workshop` database if it does not already exist.

---

### Step 2 — Create raw table

Creates `customer_retail_data` to store source transaction data.

---

### Step 3 — Load CSV

Imports customer transaction data from a **local CSV file** into MySQL.

---

### Step 4 — Validate import

Checks the **distinct customer count** after data loading.

---

### Step 5 — Create output table

Creates `retention_output_New` to store enriched retention results.

---

### Step 6 — Build retention table

Uses **Common Table Expressions (CTEs)** to:

- isolate 2023 transactions
- compute first-ever purchase
- compute first purchase in 2023
- capture first transaction attributes
- calculate lifecycle month number
- generate `M1` to `M12` flags
- insert final enriched output

---

# Execution Order

Run the SQL scripts in this order:

- 1. Sql_data_insertion.sql
- 2. Sql_retention.sql


The second script depends on the raw table created by the first script.

---

# Requirements

- **MySQL 8.0 or above**

Required because the script uses:

- CTEs
- `ROW_NUMBER()`
- window functions
- `TIMESTAMPDIFF()`

---

# Important Setup Note

Before loading the CSV, enable local file import:

```sql
SET GLOBAL local_infile = 1;

Also ensure your MySQL client supports: LOAD DATA LOCAL INFILE


