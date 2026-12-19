-- Audit the full import before filtering. Compare each month with the files.
SELECT DATE_TRUNC('month', ended_at) AS end_month, COUNT(*) AS total_rides
FROM public.rides GROUP BY 1 ORDER BY 1;

-- The primary key prevents duplicate IDs in the target. Check import logs too.
SELECT ride_id, COUNT(*) AS ride_count
FROM public.rides GROUP BY ride_id HAVING COUNT(*) > 1;

SELECT COUNT(*) AS total_rides,
       COUNT(*) - COUNT(rideable_type) AS missing_rideable_type,
       COUNT(*) - COUNT(started_at) AS missing_started_at,
       COUNT(*) - COUNT(ended_at) AS missing_ended_at,
       COUNT(*) - COUNT(start_station_name) AS missing_start_station_name,
       COUNT(*) - COUNT(start_station_id) AS missing_start_station_id,
       COUNT(*) - COUNT(end_station_name) AS missing_end_station_name,
       COUNT(*) - COUNT(end_station_id) AS missing_end_station_id,
       COUNT(*) - COUNT(start_lat) AS missing_start_lat,
       COUNT(*) - COUNT(start_lng) AS missing_start_lng,
       COUNT(*) - COUNT(end_lat) AS missing_end_lat,
       COUNT(*) - COUNT(end_lng) AS missing_end_lng,
       COUNT(*) - COUNT(member_casual) AS missing_member_casual
FROM public.rides;

-- Separate nonpositive intervals from positive short rides.
WITH durations AS (
    SELECT ended_at - started_at AS duration FROM public.rides
)
SELECT COUNT(*) AS rides,
       COUNT(*) FILTER (WHERE duration <= INTERVAL '0 seconds') AS nonpositive,
       COUNT(*) FILTER (WHERE duration > INTERVAL '0 seconds'
                         AND duration < INTERVAL '1 minute') AS short_rides,
       COUNT(*) FILTER (WHERE duration > INTERVAL '24 hours') AS long_rides,
       MIN(duration), MAX(duration), AVG(duration)
FROM durations;

-- Inspect the timing of anomalies before applying the fall-back assumption.
SELECT ride_id, started_at, ended_at, ended_at - started_at AS raw_duration,
       ended_at - started_at + INTERVAL '1 hour' AS candidate_duration
FROM public.rides WHERE ended_at <= started_at ORDER BY started_at;

-- Baseline after duration filtering alone, before the clock adjustment.
SELECT COUNT(*) AS total_rides, MIN(ended_at - started_at) AS min_duration,
       MAX(ended_at - started_at) AS max_duration, AVG(ended_at - started_at) AS avg_duration
FROM public.rides
WHERE ended_at - started_at BETWEEN INTERVAL '1 minute' AND INTERVAL '24 hours';
