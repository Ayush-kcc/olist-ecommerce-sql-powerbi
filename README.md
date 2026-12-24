# Olist E-Commerce Sales Analysis (MySQL + Power BI)

An analysis of about 100,000 orders from a Brazilian online marketplace. I used **MySQL** to answer 10 business questions and **Power BI** to build a 3-page dashboard.

**Tools:** MySQL 8, MySQL Workbench, Power BI Desktop
**Dataset:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0). Credit to Olist. The raw data is not included in this repo, so download it from Kaggle.

## Dashboard

### Page 1: Sales overview
![Sales overview](images/page1_sales_overview.png)

### Page 2: Revenue by state
![Revenue by state](images/page2_revenue_by_state.png)

### Page 3: Delivery, reviews and payments
![Delivery, reviews and payments](images/page3_delivery_reviews_payments.png)

A PDF copy of the dashboard is in `dashboard/olist_dashboard.pdf`. The editable file is `dashboard/olist_dashboard.pbix`.

## Business questions and findings

All figures use **delivered orders only**. Revenue means the **item price** and does not include freight. Currency is Brazilian reais (R$).

| # | Question | Finding |
|---|---|---|
| Q1 | How big is the business? | R$13,221,498 from 96,478 delivered orders and 93,358 customers |
| Q2 | What is the average order value? | R$137.04 |
| Q3 | How does revenue change by month? | Revenue grew about 8x from Jan 2017 (R$111,798) to Jan 2018 (R$924,645). It peaked in Nov 2017 at R$987,765, then stayed between about R$0.83M and R$0.98M a month in 2018 |
| Q4 | Which categories earn the most? | health_beauty (R$1.23M), watches_gifts (R$1.17M) and bed_bath_table (R$1.02M) lead. The top 5 bring about 40% of revenue. bed_bath_table has the most orders (9,272), but watches_gifts earns more per order |
| Q5 | Which states bring the most revenue? | São Paulo brings 38.3% of revenue. São Paulo, Rio de Janeiro and Minas Gerais together bring 63.4% |
| Q6 | What share of orders arrive late? | 8.1% of delivered orders arrive after the estimated date |
| Q7 | Do late orders get lower reviews? | Yes. Late orders average 2.57 stars (7,700 reviews) against 4.29 for on-time orders (88,652 reviews), a gap of 1.72 stars |
| Q8 | How do customers pay? | Credit card carries about 78% of the money paid, boleto about 18% |
| Q9 | Do a few sellers dominate? | No. The top seller holds only 1.72% of revenue, and the top 8 together hold about 11% |
| Q10 | How many customers buy again? | Only 3.00% of customers bought more than once |

## SQL techniques used

- Joins across up to 4 tables (`orders`, `order_items`, `customers`, `products`, `category_translation`)
- Aggregation with `GROUP BY`, `COUNT(DISTINCT ...)` and `SUM`
- `CASE WHEN` to split orders into late and on-time
- A subquery and a common table expression (CTE)
- A window function (`RANK() OVER`, `SUM() OVER`)
- Date formatting with `DATE_FORMAT`

## Things I handled carefully

- **Double counting:** an order has several items, so I used `COUNT(DISTINCT order_id)` when counting orders after joining `order_items`. Payments are analyzed in their own query, because joining them with items would multiply the rows.
- **Repeat customers:** `customer_id` is new for every order in this dataset, so I used `customer_unique_id` to find real repeat buyers.
- **Partial years:** the data has only 3 months in 2016 (1, 265 and 1 orders) and stops in August 2018. The monthly chart starts in January 2017, and I do not compare 2016 or 2018 with full years.

## Limits of this analysis

- The data covers one marketplace in Brazil, from 2016 to 2018. It may not describe the market today.
- State figures use the **customer's** state, not the seller's.
- Q7 counts **reviews**, not orders. A few orders have more than one review.
- Late orders have much lower reviews, but the data shows a link and not the cause. Damaged or wrong items could also explain low scores.
- Payment totals (about R$16.0M) are higher than revenue (R$13.2M) because they include freight and all order statuses. Orders per payment type overlap, because one order can use two payment methods.
- The 3% repeat rate covers only about two years, so it may understate repeat buying over a longer time.

## Repository structure

```
olist-ecommerce-sql-powerbi/
├── README.md
├── sql/
│   ├── 01_schema_and_load.sql      creates the tables and loads the CSV files
│   └── 02_analysis_queries.sql     the 10 analysis queries
├── dashboard/
│   ├── olist_dashboard.pbix        Power BI file
│   └── olist_dashboard.pdf         PDF copy
├── exports/                        query results used by the dashboard
└── images/                         dashboard screenshots
```

## How to reproduce

1. Download the dataset from Kaggle and put the 9 CSV files in a folder, for example `C:/olist/data`.
2. Install MySQL and enable local file loading (`SET GLOBAL local_infile = 1;`, and `OPT_LOCAL_INFILE=1` in the connection settings of MySQL Workbench).
3. Run `sql/01_schema_and_load.sql`. Change the folder path in the `LOAD DATA` lines if yours is different.
4. Run the queries in `sql/02_analysis_queries.sql`.
5. Export the results of Q3, Q4, Q5, Q7 and Q8 as CSV files (or use the ones in `exports/`), and open `dashboard/olist_dashboard.pbix` in Power BI Desktop.

## What I would do next

- Add a delivery-time analysis (days from purchase to delivery) by state.
- Test whether late delivery and low reviews also depend on the seller.
- Connect Power BI directly to MySQL instead of using CSV exports.

## Author

Ayush Kumar Singh
[LinkedIn](https://www.linkedin.com/in/ayush-kumar-singh-a0591b333/) | [GitHub](https://github.com/Ayush-kcc)
