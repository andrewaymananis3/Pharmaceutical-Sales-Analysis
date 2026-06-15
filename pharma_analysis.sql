-- ============================================================
-- Pharmaceutical Sales Analysis - MySQL
-- Dataset: 6 years of daily pharmaceutical sales (2014-2019)
-- 8 drug categories | 2,106 rows
-- ============================================================

USE pharma_db;

-- ------------------------------------------------------------
-- 1. INITIAL EXPLORATION
-- ------------------------------------------------------------

-- Preview the data
SELECT * FROM salesdaily LIMIT 5;

-- How many rows, date range, and how many years does the data cover?
SELECT
    COUNT(*)              AS total_rows,
    MIN(datum)            AS earliest_date,
    MAX(datum)            AS latest_date,
    COUNT(DISTINCT Year)  AS years_covered
FROM salesdaily;

-- Days of data available per year
SELECT Year, COUNT(*) AS days_exist
FROM salesdaily
GROUP BY Year
ORDER BY Year;

-- ------------------------------------------------------------
-- 2. DATA CLEANING - convert text date to proper DATE type
-- ------------------------------------------------------------

SET SQL_SAFE_UPDATES = 0;

-- Convert the text 'datum' column (m/d/Y) into a real DATE column
UPDATE salesdaily
SET datum_date = STR_TO_DATE(datum, '%m/%d/%Y');

-- Confirm the conversion worked
SELECT MIN(datum_date), MAX(datum_date) FROM salesdaily;

-- ------------------------------------------------------------
-- 3. DATA QUALITY CHECKS
-- ------------------------------------------------------------

-- Check for gaps in the daily date sequence (using a window function)
WITH date_gaps AS (
    SELECT
        datum_date,
        LAG(datum_date) OVER (ORDER BY datum_date) AS previous_day,
        DATEDIFF(datum_date, LAG(datum_date) OVER (ORDER BY datum_date)) AS gap
    FROM salesdaily
)
SELECT *
FROM date_gaps
WHERE gap > 1
ORDER BY datum_date;

-- Check each drug column for NULL values
SELECT
    SUM(M01AB IS NULL) AS m01ab_nulls,
    SUM(M01AE IS NULL) AS m01ae_nulls,
    SUM(N02BA IS NULL) AS n02ba_nulls,
    SUM(N02BE IS NULL) AS n02be_nulls,
    SUM(N05B  IS NULL) AS n05b_nulls,
    SUM(N05C  IS NULL) AS n05c_nulls,
    SUM(R03   IS NULL) AS r03_nulls,
    SUM(R06   IS NULL) AS r06_nulls
FROM salesdaily;

-- Check each drug column for zero and negative values
SELECT
    SUM(M01AB = 0) AS m01ab_zeros, SUM(M01AB < 0) AS m01ab_negatives,
    SUM(M01AE = 0) AS m01ae_zeros, SUM(M01AE < 0) AS m01ae_negatives,
    SUM(N02BA = 0) AS n02ba_zeros, SUM(N02BA < 0) AS n02ba_negatives,
    SUM(N02BE = 0) AS n02be_zeros, SUM(N02BE < 0) AS n02be_negatives,
    SUM(N05B  = 0) AS n05b_zeros,  SUM(N05B  < 0) AS n05b_negatives,
    SUM(N05C  = 0) AS n05c_zeros,  SUM(N05C  < 0) AS n05c_negatives,
    SUM(R03   = 0) AS r03_zeros,   SUM(R03   < 0) AS r03_negatives,
    SUM(R06   = 0) AS r06_zeros,   SUM(R06   < 0) AS r06_negatives
FROM salesdaily;

-- Investigate N05C (suspected sparse) - % of zero-sales days per year
SELECT
    Year,
    SUM(N05C = 0) AS zero_days,
    COUNT(*)      AS total_days,
    ROUND(SUM(N05C = 0) / COUNT(*) * 100, 1) AS pct_zero
FROM salesdaily
GROUP BY Year
ORDER BY Year;

-- Check duplicate dates (data integrity)
SELECT datum_date, COUNT(*) AS row_count
FROM salesdaily
GROUP BY datum_date
HAVING COUNT(*) > 1;

-- ------------------------------------------------------------
-- 4. ANALYSIS
-- ------------------------------------------------------------

-- Summary statistics per drug category (min, max, avg, std dev)
SELECT 'M01AB' AS drug, MIN(M01AB) AS min_val, MAX(M01AB) AS max_val,
       ROUND(AVG(M01AB),2) AS avg_val, ROUND(STDDEV(M01AB),2) AS std_val FROM salesdaily
UNION ALL
SELECT 'M01AE', MIN(M01AE), MAX(M01AE), ROUND(AVG(M01AE),2), ROUND(STDDEV(M01AE),2) FROM salesdaily
UNION ALL
SELECT 'N02BA', MIN(N02BA), MAX(N02BA), ROUND(AVG(N02BA),2), ROUND(STDDEV(N02BA),2) FROM salesdaily
UNION ALL
SELECT 'N02BE', MIN(N02BE), MAX(N02BE), ROUND(AVG(N02BE),2), ROUND(STDDEV(N02BE),2) FROM salesdaily
UNION ALL
SELECT 'N05B',  MIN(N05B),  MAX(N05B),  ROUND(AVG(N05B),2),  ROUND(STDDEV(N05B),2)  FROM salesdaily
UNION ALL
SELECT 'N05C',  MIN(N05C),  MAX(N05C),  ROUND(AVG(N05C),2),  ROUND(STDDEV(N05C),2)  FROM salesdaily
UNION ALL
SELECT 'R03',   MIN(R03),   MAX(R03),   ROUND(AVG(R03),2),   ROUND(STDDEV(R03),2)   FROM salesdaily
UNION ALL
SELECT 'R06',   MIN(R06),   MAX(R06),   ROUND(AVG(R06),2),   ROUND(STDDEV(R06),2)   FROM salesdaily;

-- Monthly seasonality for R03 (respiratory) - avg sales and zero-days by month
SELECT
    Month,
    ROUND(AVG(R03), 2) AS avg_sales,
    SUM(R03 = 0)       AS zero_days,
    COUNT(*)           AS total_days,
    ROUND(SUM(R03 = 0) / COUNT(*) * 100, 1) AS pct_zero
FROM salesdaily
GROUP BY Month
ORDER BY Month;

-- Highest-volume N02BE sales days
SELECT datum_date, Year, Month, `Weekday Name`,
       M01AB, M01AE, N02BA, N02BE, N05B, N05C, R03, R06
FROM salesdaily
WHERE N02BE > 100
ORDER BY N02BE DESC;

-- ------------------------------------------------------------
-- 5. EXPORT QUERY (used to feed Power BI)
-- ------------------------------------------------------------

SELECT
    datum_date, Year, Month, `Weekday Name`,
    M01AB, M01AE, N02BA, N02BE, N05B, N05C, R03, R06
FROM salesdaily
ORDER BY datum_date;
