-- Divvy 2025 | Run each read-only query separately after 07_validation.sql.
-- Monthly metrics use trip end month. The raw table contains the 12 monthly files.

-- 10. Month-over-month growth by rider type. January has no prior month.
WITH monthly AS (
    SELECT date_trunc('month', ended_at) AS ride_month, member_casual,
           count(*) AS total_rides
    FROM public.rides
    WHERE ended_at >= DATE '2025-01-01' AND ended_at < DATE '2026-01-01'
    GROUP BY 1, 2
), growth AS (
    SELECT monthly.*, lag(total_rides) OVER (
        PARTITION BY member_casual ORDER BY ride_month
    ) AS previous_month_rides
    FROM monthly
)
SELECT growth.*,
       round(100.0 * (total_rides - previous_month_rides)
             / nullif(previous_month_rides, 0), 2) AS growth_percentage
FROM growth
ORDER BY member_casual, ride_month;

-- 11. Rank named origins separately for each group. Keep ties at rank ten.
WITH usage_counts AS (
    SELECT member_casual, start_station_name, count(*) AS total_rides
    FROM public.rides
    WHERE start_station_name IS NOT NULL
    GROUP BY 1, 2
), ranked AS (
    SELECT usage_counts.*, rank() OVER (
        PARTITION BY member_casual ORDER BY total_rides DESC
    ) AS station_rank
    FROM usage_counts
)
SELECT * FROM ranked
WHERE station_rank <= 10
ORDER BY member_casual, station_rank, start_station_name;

-- 12. Split station names into four nearly equal groups by casual volume.
-- The name breaks ties. Denominator includes only named casual departures.
WITH stations AS (
    SELECT start_station_name,
           count(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
           count(*) FILTER (WHERE member_casual = 'member') AS member_rides
    FROM public.rides
    WHERE start_station_name IS NOT NULL
    GROUP BY start_station_name
), segments AS (
    SELECT stations.*, ntile(4) OVER (
        ORDER BY casual_rides DESC, start_station_name
    ) AS segment
    FROM stations
)
SELECT segment, count(*) AS station_count, sum(casual_rides) AS total_casual_rides,
       sum(member_rides) AS total_member_rides, round(avg(casual_rides), 2) AS avg_casual_rides,
       round(100.0 * sum(casual_rides) / nullif(sum(sum(casual_rides)) OVER (), 0), 2)
           AS casual_ride_share
FROM segments
GROUP BY segment ORDER BY segment;

-- 13. Track the share of each group's annual volume reached by month end.
WITH monthly AS (
    SELECT date_trunc('month', ended_at) AS ride_month, member_casual,
           count(*) AS total_rides
    FROM public.rides
    WHERE ended_at >= DATE '2025-01-01' AND ended_at < DATE '2026-01-01'
    GROUP BY 1, 2
)
SELECT monthly.*, sum(total_rides) OVER running AS cumulative_rides,
       round(100.0 * sum(total_rides) OVER running
             / nullif(sum(total_rides) OVER (PARTITION BY member_casual), 0), 2)
           AS cumulative_percentage
FROM monthly
WINDOW running AS (PARTITION BY member_casual ORDER BY ride_month
                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
ORDER BY member_casual, ride_month;

-- 14. Compare duration distributions in minutes on the screened sample.
WITH stats AS (
    SELECT member_casual, count(*) AS total_rides,
           round(avg(ride_duration_minutes), 2) AS mean_duration,
           percentile_cont(ARRAY[0.25, 0.50, 0.75])
               WITHIN GROUP (ORDER BY ride_duration_minutes::double precision) AS q
    FROM public.rides_enriched
    GROUP BY member_casual
)
SELECT member_casual, total_rides, mean_duration,
       round(q[2]::numeric, 2) AS median_duration,
       round(q[1]::numeric, 2) AS first_quartile,
       round(q[3]::numeric, 2) AS third_quartile,
       round((q[3] - q[1])::numeric, 2) AS iqr_minutes
FROM stats ORDER BY member_casual;
