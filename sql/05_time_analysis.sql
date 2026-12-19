-- 4. End month matches the monthly import audit.
SELECT EXTRACT(MONTH FROM ended_at) AS month_number,
       TO_CHAR(ended_at, 'FMMonth') AS month_name,
       COUNT(*) AS total_rides,
       COUNT(*) FILTER (WHERE member_casual = 'member') AS member_rides,
       COUNT(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
       ROUND(100.0 * COUNT(*) FILTER (WHERE member_casual = 'casual') / COUNT(*), 2)
           AS casual_percentage
FROM public.rides GROUP BY 1, 2 ORDER BY 1;

-- 5. Normalize by observed days to compare weekdays with weekends.
SELECT member_casual, day_type, COUNT(*) AS total_rides,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 2)
           AS ride_percentage,
       ROUND(AVG(ride_duration_minutes), 2) AS avg_duration_minutes,
       ROUND(COUNT(*)::NUMERIC / COUNT(DISTINCT ride_date), 2) AS avg_daily_rides
FROM public.rides_enriched
WHERE ride_date BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
GROUP BY member_casual, day_type ORDER BY member_casual, day_type;

-- 6. Compare hourly volume and casual share separately.
SELECT ride_hour, COUNT(*) AS total_rides,
       COUNT(*) FILTER (WHERE member_casual = 'member') AS member_rides,
       COUNT(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
       ROUND(100.0 * COUNT(*) FILTER (WHERE member_casual = 'casual') / COUNT(*), 2)
           AS casual_percentage
FROM public.rides_enriched
WHERE ride_date BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
GROUP BY ride_hour ORDER BY ride_hour;

-- 7. Seasonal distribution within each category.
SELECT season, member_casual, COUNT(*) AS total_rides,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 2)
           AS seasonal_percentage,
       ROUND(AVG(ride_duration_minutes), 2) AS avg_duration_minutes,
       ROUND(COUNT(*)::NUMERIC / COUNT(DISTINCT ride_date), 2) AS avg_daily_rides
FROM public.rides_enriched
WHERE ride_date BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
GROUP BY season, member_casual ORDER BY member_casual, total_rides DESC;
