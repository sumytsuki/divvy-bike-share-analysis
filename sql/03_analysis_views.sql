-- Fresh setup only. Keep existing views intact if already installed.
-- Both local timestamps must fall in the repeated hour in Chicago.
CREATE VIEW public.rides_cleaned AS
WITH flagged AS (
    SELECT r.*,
           (ended_at < started_at
            AND started_at < TIMESTAMP '2025-11-02 02:00'
            AND ended_at >= TIMESTAMP '2025-11-02 01:00') AS was_adjusted
    FROM public.rides r
), adjusted AS (
    SELECT f.*, ended_at - started_at
           + CASE WHEN was_adjusted THEN INTERVAL '1 hour'
                  ELSE INTERVAL '0 seconds' END AS ride_duration
    FROM flagged f
)
SELECT ride_id, rideable_type, started_at, ended_at,
       start_station_name, start_station_id, end_station_name, end_station_id,
       start_lat, start_lng, end_lat, end_lng, member_casual,
       ride_duration, was_adjusted AS dst_adjusted
FROM adjusted
WHERE ride_duration BETWEEN INTERVAL '1 minute' AND INTERVAL '24 hours';

-- Derive calendar attributes from departure time. ISO Monday = 1.
CREATE VIEW public.rides_enriched AS
SELECT c.*,
       ROUND(EXTRACT(EPOCH FROM ride_duration) / 60, 2) AS ride_duration_minutes,
       started_at::DATE AS ride_date,
       EXTRACT(MONTH FROM started_at) AS ride_month,
       TO_CHAR(started_at, 'FMMonth') AS ride_month_name,
       EXTRACT(ISODOW FROM started_at) AS ride_day_number,
       TO_CHAR(started_at, 'FMDay') AS ride_day,
       EXTRACT(HOUR FROM started_at) AS ride_hour,
       CASE WHEN EXTRACT(ISODOW FROM started_at) IN (6,7)
            THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       CASE WHEN EXTRACT(HOUR FROM started_at) BETWEEN 6 AND 11 THEN 'Morning'
            WHEN EXTRACT(HOUR FROM started_at) BETWEEN 12 AND 16 THEN 'Afternoon'
            WHEN EXTRACT(HOUR FROM started_at) BETWEEN 17 AND 21 THEN 'Evening'
            ELSE 'Night' END AS time_of_day,
       CASE WHEN EXTRACT(MONTH FROM started_at) IN (12,1,2) THEN 'Winter'
            WHEN EXTRACT(MONTH FROM started_at) IN (3,4,5) THEN 'Spring'
            WHEN EXTRACT(MONTH FROM started_at) IN (6,7,8) THEN 'Summer'
            ELSE 'Autumn' END AS season
FROM public.rides_cleaned c;
