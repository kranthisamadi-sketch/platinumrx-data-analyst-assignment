-- Q1: Revenue from each sales channel in year 2021
SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- Q2: Top 10 most valuable customers in year 2021
SELECT
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c
    ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

-- Q3: Month wise revenue, expense, profit, status for year 2021
WITH rev AS (
    SELECT
        MONTH(datetime) AS mn,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
),
exp AS (
    SELECT
        MONTH(datetime) AS mn,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
)
SELECT
    COALESCE(r.mn, e.mn) AS month,
    COALESCE(r.revenue, 0) AS revenue,
    COALESCE(e.expense, 0) AS expense,
    COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
    CASE
        WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0
            THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM rev r
RIGHT JOIN exp e
    ON r.mn = e.mn
UNION
SELECT
    r.mn AS month,
    r.revenue,
    0 AS expense,
    r.revenue AS profit,
    CASE
        WHEN r.revenue > 0 THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM rev r
WHERE r.mn NOT IN (SELECT mn FROM exp)
ORDER BY month;

-- Q4: For each city, most profitable clinic for a given month (2021-09)
WITH clinic_revenue AS (
    SELECT
        cs.cid,
        cl.city,
        YEAR(cs.datetime) AS yr,
        MONTH(cs.datetime) AS mn,
        SUM(cs.amount) AS revenue
    FROM clinic_sales cs
    JOIN clinics cl
        ON cs.cid = cl.cid
    GROUP BY cs.cid, cl.city, YEAR(cs.datetime), MONTH(cs.datetime)
),
clinic_expense AS (
    SELECT
        e.cid,
        YEAR(e.datetime) AS yr,
        MONTH(e.datetime) AS mn,
        SUM(e.amount) AS expense
    FROM expenses e
    GROUP BY e.cid, YEAR(e.datetime), MONTH(e.datetime)
),
profit_joined AS (
    SELECT
        cr.city,
        cr.cid,
        cr.yr,
        cr.mn,
        cr.revenue - COALESCE(ce.expense, 0) AS profit
    FROM clinic_revenue cr
    LEFT JOIN clinic_expense ce
        ON cr.cid = ce.cid
       AND cr.yr = ce.yr
       AND cr.mn = ce.mn
)
SELECT city, cid, yr, mn, profit
FROM (
    SELECT
        city,
        cid,
        yr,
        mn,
        profit,
        RANK() OVER (
            PARTITION BY city, yr, mn
            ORDER BY profit DESC
        ) AS rnk
    FROM profit_joined
) t
WHERE yr = 2021
  AND mn = 9
  AND rnk = 1;


-- Q5: For each state, second least profitable clinic for a given month (2021-09)
WITH clinic_revenue AS (
    SELECT
        cs.cid,
        cl.state,
        YEAR(cs.datetime) AS yr,
        MONTH(cs.datetime) AS mn,
        SUM(cs.amount) AS revenue
    FROM clinic_sales cs
    JOIN clinics cl
        ON cs.cid = cl.cid
    GROUP BY cs.cid, cl.state, YEAR(cs.datetime), MONTH(cs.datetime)
),
clinic_expense AS (
    SELECT
        e.cid,
        YEAR(e.datetime) AS yr,
        MONTH(e.datetime) AS mn,
        SUM(e.amount) AS expense
    FROM expenses e
    GROUP BY e.cid, YEAR(e.datetime), MONTH(e.datetime)
),
profit_joined AS (
    SELECT
        cr.state,
        cr.cid,
        cr.yr,
        cr.mn,
        cr.revenue - COALESCE(ce.expense, 0) AS profit
    FROM clinic_revenue cr
    LEFT JOIN clinic_expense ce
        ON cr.cid = ce.cid
       AND cr.yr = ce.yr
       AND cr.mn = ce.mn
)
SELECT state, cid, yr, mn, profit
FROM (
    SELECT
        state,
        cid,
        yr,
        mn,
        profit,
        DENSE_RANK() OVER (
            PARTITION BY state, yr, mn
            ORDER BY profit ASC
        ) AS rnk
    FROM profit_joined
) t
WHERE yr = 2021
  AND mn = 9
  AND rnk = 2;
