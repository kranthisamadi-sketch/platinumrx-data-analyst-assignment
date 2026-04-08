-- Q1: For every user, get user_id and last booked room_no
SELECT user_id, room_no
FROM (
    SELECT
        b.user_id,
        b.room_no,
        ROW_NUMBER() OVER (
            PARTITION BY b.user_id
            ORDER BY b.booking_date DESC
        ) AS rn
    FROM bookings b
) t
WHERE rn = 1;

-- Q2: Booking_id and total billing amount for bookings in November 2021
SELECT
    bc.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM booking_commercials bc
JOIN items i
    ON bc.item_id = i.item_id
JOIN bookings b
    ON bc.booking_id = b.booking_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date <  '2021-12-01'
GROUP BY bc.booking_id;

-- Q3: Bill_id and bill amount of all bills in October 2021 having bill amount > 1000
SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date <  '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

-- Q4: Most ordered and least ordered item of each month of year 2021
WITH item_monthly AS (
    SELECT
        YEAR(bc.bill_date)  AS yr,
        MONTH(bc.bill_date) AS mn,
        i.item_id,
        i.item_name,
        SUM(bc.item_quantity) AS qty
    FROM booking_commercials bc
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date <  '2022-01-01'
    GROUP BY YEAR(bc.bill_date),
             MONTH(bc.bill_date),
             i.item_id,
             i.item_name
),
ranked AS (
    SELECT
        yr,
        mn,
        item_id,
        item_name,
        qty,
        RANK() OVER (PARTITION BY yr, mn ORDER BY qty DESC) AS r_most,
        RANK() OVER (PARTITION BY yr, mn ORDER BY qty ASC)  AS r_least
    FROM item_monthly
)
SELECT
    yr,
    mn,
    item_id,
    item_name,
    qty,
    CASE
        WHEN r_most = 1 THEN 'most_ordered'
        WHEN r_least = 1 THEN 'least_ordered'
    END AS flag
FROM ranked
WHERE r_most = 1 OR r_least = 1
ORDER BY yr, mn, flag;

-- Q5: Customers with the second highest bill value of each month of year 2021
WITH bills AS (
    SELECT
        YEAR(bc.bill_date)  AS yr,
        MONTH(bc.bill_date) AS mn,
        bc.bill_id,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i
        ON bc.item_id = i.item_id
    JOIN bookings b
        ON bc.booking_id = b.booking_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date <  '2022-01-01'
    GROUP BY YEAR(bc.bill_date),
             MONTH(bc.bill_date),
             bc.bill_id,
             b.user_id
),
ranked AS (
    SELECT
        yr,
        mn,
        bill_id,
        user_id,
        bill_amount,
        DENSE_RANK() OVER (
            PARTITION BY yr, mn
            ORDER BY bill_amount DESC
        ) AS bill_rank
    FROM bills
)
SELECT
    yr,
    mn,
    bill_id,
    user_id,
    bill_amount
FROM ranked
WHERE bill_rank = 2
ORDER BY yr, mn, bill_amount DESC;
