-- 01_kpis
SELECT COUNT(DISTINCT Store)                         AS stores,
       COUNT(*)                                       AS store_days,
       MIN(Date)                                      AS first_day,
       MAX(Date)                                      AS last_day,
       ROUND(SUM(Sales) / 1e6, 1)                     AS total_sales_millions,
       ROUND(AVG(Sales), 0)                           AS avg_sales_per_store_day,
       ROUND(SUM(Sales) / SUM(Customers), 2)          AS spend_per_customer
FROM sales;

-- 02_monthly_growth
WITH monthly AS (
    SELECT strftime(Date, '%Y-%m') AS month,
           SUM(Sales)              AS sales,
           COUNT(DISTINCT Store)   AS active_stores
    FROM sales
    GROUP BY 1
)
SELECT month, sales, active_stores,
       sales - LAG(sales) OVER (ORDER BY month)                                   AS delta,
       ROUND(100.0 * (sales - LAG(sales)     OVER (ORDER BY month))
                   / LAG(sales)              OVER (ORDER BY month), 1)            AS mom_growth_pct,
       ROUND(100.0 * (sales - LAG(sales, 12) OVER (ORDER BY month))
                   / LAG(sales, 12)          OVER (ORDER BY month), 1)            AS yoy_growth_pct
FROM monthly
ORDER BY month;

-- 03_top10_stores
WITH s AS (
    SELECT Store, StoreType, Assortment, SUM(Sales) AS sales, AVG(Sales) AS avg_daily_sales
    FROM sales
    GROUP BY 1, 2, 3
), r AS (
    SELECT *,
           RANK() OVER (ORDER BY sales DESC)                       AS rnk,
           ROUND(100.0 * sales / SUM(sales) OVER (), 2)            AS share_pct
    FROM s
)
SELECT * FROM r WHERE rnk <= 10 ORDER BY rnk;

-- 04_pareto_stores
WITH s AS (
    SELECT Store, SUM(Sales) AS sales FROM sales GROUP BY 1
), r AS (
    SELECT Store, sales,
           ROW_NUMBER() OVER (ORDER BY sales DESC) AS rnk,
           COUNT(*) OVER ()                         AS n_stores
    FROM s
)
SELECT Store, sales, rnk,
       ROUND(100.0 * rnk / n_stores, 1)                                           AS store_pct,
       ROUND(100.0 * SUM(sales) OVER (ORDER BY rnk) / SUM(sales) OVER (), 1)      AS cum_sales_pct
FROM r
ORDER BY rnk;

-- 05_store_type_assortment
SELECT StoreType, Assortment,
       COUNT(DISTINCT Store)                   AS stores,
       ROUND(AVG(Sales), 0)                    AS avg_sales,
       ROUND(AVG(Customers), 0)                AS avg_customers,
       ROUND(SUM(Sales) / SUM(Customers), 2)   AS spend_per_customer
FROM sales
GROUP BY 1, 2
ORDER BY avg_sales DESC;

-- 06_promo_effect_by_type
SELECT StoreType,
       ROUND(AVG(CASE WHEN Promo = 1 THEN Sales END), 0) AS sales_promo,
       ROUND(AVG(CASE WHEN Promo = 0 THEN Sales END), 0) AS sales_no_promo,
       ROUND(100.0 * (AVG(CASE WHEN Promo = 1 THEN Sales END)
                    / AVG(CASE WHEN Promo = 0 THEN Sales END) - 1), 1) AS uplift_pct
FROM sales
GROUP BY 1
ORDER BY 1;

-- 07_weekday_profile
SELECT DayOfWeek,
       COUNT(*)                 AS store_days,
       ROUND(AVG(Sales), 0)     AS avg_sales,
       ROUND(AVG(Customers), 0) AS avg_customers
FROM sales
GROUP BY 1
ORDER BY 1;

-- 08_cumulative_sales_by_year
WITH d AS (
    SELECT Year, Month, SUM(Sales) AS sales FROM sales GROUP BY 1, 2
)
SELECT Year, Month, sales,
       SUM(sales) OVER (PARTITION BY Year ORDER BY Month) AS cum_sales_ytd
FROM d
ORDER BY 1, 2;

-- 09_holiday_effect
SELECT CASE StateHoliday WHEN '0' THEN 'No holiday' WHEN 'a' THEN 'Public holiday'
                         WHEN 'b' THEN 'Easter'     WHEN 'c' THEN 'Christmas' END AS holiday,
       COUNT(*)             AS store_days,
       ROUND(AVG(Sales), 0) AS avg_sales
FROM sales
GROUP BY 1
ORDER BY avg_sales DESC;

-- 10_store_features
SELECT Store, ANY_VALUE(StoreType) AS StoreType, ANY_VALUE(Assortment) AS Assortment,
       ANY_VALUE(CompetitionDistance) AS CompetitionDistance,
       AVG(Sales)                          AS avg_sales,
       AVG(Customers)                      AS avg_customers,
       SUM(Sales) / SUM(Customers)         AS spend_per_customer,
       AVG(CASE WHEN Promo = 1 THEN Sales END)
         / AVG(CASE WHEN Promo = 0 THEN Sales END) - 1  AS promo_uplift
FROM sales
GROUP BY Store;

