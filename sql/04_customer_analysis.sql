-- 1. Share of all rides by membership category.
SELECT member_casual, COUNT(*) AS total_rides,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS ride_percentage
FROM public.rides GROUP BY member_casual ORDER BY total_rides DESC;

-- 2. Compare durations, rounding only the group mean.
SELECT member_casual, COUNT(*) AS total_rides,
       ROUND(AVG(EXTRACT(EPOCH FROM ride_duration)) / 60, 2) AS avg_duration_minutes
FROM public.rides_enriched GROUP BY member_casual ORDER BY avg_duration_minutes DESC;

-- 3. Each membership category has its own denominator.
SELECT member_casual, rideable_type, COUNT(*) AS total_rides,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 2)
           AS preference_percentage
FROM public.rides GROUP BY member_casual, rideable_type
ORDER BY member_casual, total_rides DESC;
