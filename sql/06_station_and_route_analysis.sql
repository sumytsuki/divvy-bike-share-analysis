-- 8. Rank named departure stations by casual volume.
SELECT start_station_name, COUNT(*) AS total_rides,
       COUNT(*) FILTER (WHERE member_casual = 'member') AS member_rides,
       COUNT(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
       ROUND(100.0 * COUNT(*) FILTER (WHERE member_casual = 'casual') / COUNT(*), 2)
           AS casual_percentage
FROM public.rides WHERE start_station_name IS NOT NULL
GROUP BY start_station_name ORDER BY casual_rides DESC, start_station_name LIMIT 10;

-- 9. Station pairs describe endpoints only. The path is unknown.
SELECT start_station_name, end_station_name, COUNT(*) AS total_rides,
       ROUND(AVG(ride_duration_minutes), 2) AS avg_duration_minutes
FROM public.rides_enriched
WHERE member_casual = 'casual'
  AND start_station_name IS NOT NULL AND end_station_name IS NOT NULL
GROUP BY start_station_name, end_station_name
ORDER BY total_rides DESC, start_station_name, end_station_name LIMIT 10;

-- 9.1. Use all eligible pairs and compare IDs to measure returns.
SELECT member_casual, COUNT(*) AS total_rides,
       COUNT(*) FILTER (WHERE start_station_id = end_station_id) AS round_trips,
       COUNT(*) FILTER (WHERE start_station_id <> end_station_id) AS one_way_trips,
       ROUND(100.0 * COUNT(*) FILTER (WHERE start_station_id = end_station_id)
             / COUNT(*), 2) AS round_trip_percentage
FROM public.rides_enriched
WHERE start_station_id IS NOT NULL AND end_station_id IS NOT NULL
GROUP BY member_casual ORDER BY member_casual;
