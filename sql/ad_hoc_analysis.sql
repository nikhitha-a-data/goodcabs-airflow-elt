-- =============================================================================
-- GOODCABS ANALYTICS - SQL AD-HOC & BUSINESS PERFORMANCE QUERIES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Query 1: City-Level Trip Performance & Fare Distribution
-- Question: What are the total trips, average fare per km, average fare per trip,
-- and percentage contribution to overall trip volume for each city?
-- -----------------------------------------------------------------------------
SELECT 
    t1.city_name,
    COUNT(t2.trip_id) AS `total_trip`,
    SUM(t2.fare_amount) / SUM(t2.distance_travelled_km) AS `avg_fare_per_km`,
    SUM(t2.fare_amount) AS `avg_fare_per_trip`,
    ROUND((COUNT(t2.trip_id) * 100.0) / (SELECT COUNT(*) FROM fact_trips), 2) AS cntb_total_trips
FROM dim_city t1
JOIN fact_trips t2 
    ON t1.city_id = t2.city_id
GROUP BY t1.city_name;


-- -----------------------------------------------------------------------------
-- Query 2: Target vs. Actual Trips Variance Analysis
-- Question: How do actual monthly trip counts compare against city target numbers, 
-- and which cities were above or below their target with variance percentages?
-- -----------------------------------------------------------------------------
WITH A AS (
    SELECT 
        city_id,
        DATE_FORMAT(date, "%M") AS `month_name`,
        COUNT(trip_id) AS `actual_trips`
    FROM trips_db.fact_trips
    GROUP BY city_id, DATE_FORMAT(date, "%M")
)
SELECT 
    t3.city_name,
    A.month_name,
    A.actual_trips,
    t2.total_target_trips AS `target_trips`,
    CASE
        WHEN A.actual_trips > t2.total_target_trips THEN 'above_target'
        ELSE 'below_target'
    END AS `performance_status`,
    ROUND(((A.actual_trips - t2.total_target_trips) * 100.0) / NULLIF(t2.total_target_trips, 0), 2) AS pct_difference
FROM targets_db.monthly_target_trips t2 
INNER JOIN trips_db.dim_city t3 
    ON t2.city_id = t3.city_id
INNER JOIN A 
    ON A.city_id = t3.city_id 
   AND A.month_name = DATE_FORMAT(t2.month, "%M");


-- -----------------------------------------------------------------------------
-- Query 3: Repeat Passenger Frequency Distribution
-- Question: What is the distribution of repeat passengers taking between 2 to 10
-- trips across each city?
-- -----------------------------------------------------------------------------
SELECT 
    c.city_name,
    SUM(CASE WHEN r.trip_count = '2-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `2-Trips`,
    SUM(CASE WHEN r.trip_count = '3-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `3-Trips`,
    SUM(CASE WHEN r.trip_count = '4-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `4-Trips`,
    SUM(CASE WHEN r.trip_count = '5-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `5-Trips`,
    SUM(CASE WHEN r.trip_count = '6-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `6-Trips`,
    SUM(CASE WHEN r.trip_count = '7-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `7-Trips`,
    SUM(CASE WHEN r.trip_count = '8-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `8-Trips`,
    SUM(CASE WHEN r.trip_count = '9-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `9-Trips`,
    SUM(CASE WHEN r.trip_count = '10-Trips' THEN r.repeat_passenger_count ELSE 0 END) AS `10-Trips`
FROM trips_db.dim_city c
INNER JOIN trips_db.dim_repeat_trip_distribution r 
    ON c.city_id = r.city_id
GROUP BY c.city_name;


-- -----------------------------------------------------------------------------
-- Query 4: Top 3 and Bottom 3 City Ranking by New Passenger Volume
-- Question: Which cities generate the highest (Top 3) and lowest (Bottom 3) 
-- total new passenger volumes?
-- -----------------------------------------------------------------------------
WITH A AS (
    SELECT 
        t1.city_name,
        SUM(t2.new_passengers) AS `total_new_pasg`
    FROM dim_city t1
    JOIN fact_passenger_summary t2 
        ON t1.city_id = t2.city_id
    GROUP BY t1.city_name
),
B AS (
    SELECT 
        A.city_name,
        A.total_new_pasg,
        ROW_NUMBER() OVER(ORDER BY A.total_new_pasg ASC) AS `Bottom`,
        ROW_NUMBER() OVER(ORDER BY A.total_new_pasg DESC) AS `Top`
    FROM A
) 
SELECT 
    B.city_name,
    B.total_new_pasg,
    CASE 
        WHEN B.Bottom <= 3 THEN 'Bottom 3'
        WHEN B.Top <= 3 THEN 'Top 3'
    END AS performance_rank
FROM B
WHERE B.Bottom <= 3 OR B.Top <= 3
ORDER BY B.total_new_pasg DESC;


-- -----------------------------------------------------------------------------
-- Query 5: Peak Revenue Month & Revenue Share per City
-- Question: Which month generated the highest revenue for each city, and what 
-- percentage did that month contribute to the city's total 6-month revenue?
-- -----------------------------------------------------------------------------
WITH A AS (
    SELECT 
        t1.city_name,
        SUM(t2.fare_amount) AS `revenue`,
        DATE_FORMAT(t2.date, "%M") AS `month`
    FROM dim_city t1
    JOIN fact_trips t2 
        ON t1.city_id = t2.city_id
    GROUP BY t1.city_name, DATE_FORMAT(t2.date, "%M")
),
B AS (
    SELECT 
        A.city_name,
        A.revenue,
        A.month,
        DENSE_RANK() OVER(PARTITION BY A.city_name ORDER BY A.revenue DESC) AS `hig_reve_month`,
        SUM(A.revenue) OVER(PARTITION BY A.city_name) AS `total_6_month_revenue`
    FROM A
)
SELECT 
    B.city_name,
    B.month AS `highest_revenue_month`,
    B.revenue,
    ROUND((B.revenue * 100.0) / (B.total_6_month_revenue), 2) AS `contrib_%`
FROM B 
WHERE B.hig_reve_month = 1
ORDER BY B.revenue DESC;


-- -----------------------------------------------------------------------------
-- Query 6: Monthly vs. Overall City Repeat Passenger Rate
-- Question: What is the monthly repeat passenger rate for each city, and how 
-- does it compare to the overall citywide repeat passenger rate across 6 months?
-- -----------------------------------------------------------------------------
WITH A AS (
    SELECT 
        t1.city_name,
        DATE_FORMAT(t2.month, "%M") AS `month`,
        t2.repeat_passengers,
        t2.total_passengers,
        ROUND((t2.repeat_passengers * 100.0) / (t2.total_passengers), 2) AS `monthly_repeat_passenger_rate`
    FROM dim_city t1
    JOIN fact_passenger_summary t2 
        ON t1.city_id = t2.city_id
),
B AS (
    SELECT 
        A.city_name,
        A.month,
        A.repeat_passengers,
        A.total_passengers,
        A.monthly_repeat_passenger_rate,
        SUM(A.repeat_passengers) OVER(PARTITION BY A.city_name) AS `city_total_repeat`,
        SUM(A.total_passengers) OVER(PARTITION BY A.city_name) AS `city_total_passenger`
    FROM A
)
SELECT
    B.city_name,
    B.month,
    B.repeat_passengers,
    B.total_passengers,
    B.monthly_repeat_passenger_rate,
    ROUND((B.city_total_repeat * 100.0) / (B.city_total_passenger), 2) AS `city_repeat_pass_rate`
FROM B
ORDER BY B.city_name, FIELD(B.month, 'January', 'February', 'March', 'April', 'May', 'June');