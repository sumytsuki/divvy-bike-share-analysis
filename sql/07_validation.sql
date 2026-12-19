-- Read-only checks against the reported 2025 snapshot.
WITH metrics AS (
    SELECT COUNT(*) AS cleaned,
           COUNT(*) FILTER (WHERE dst_adjusted) AS adjusted,
           COUNT(*) FILTER (WHERE ride_date BETWEEN DATE '2025-01-01'
                            AND DATE '2025-12-31') AS departures,
           COUNT(*) FILTER (WHERE start_station_id IS NOT NULL
                            AND end_station_id IS NOT NULL) AS paired
    FROM public.rides_enriched
)
SELECT label, observed, expected, observed = expected AS passed
FROM metrics
CROSS JOIN LATERAL (VALUES
    ('Raw rides', (SELECT COUNT(*) FROM public.rides), 5552994),
    ('Duration sample', cleaned, 5400037),
    ('Fall-back adjustments', adjusted, 29),
    ('2025 departures in duration sample', departures, 5399984),
    ('Complete station ID pairs in duration sample', paired, 3661559)
) AS checks(label, observed, expected);

SELECT COUNT(*) AS total_rides, COUNT(*) FILTER (WHERE dst_adjusted) AS adjusted_rides,
       MIN(ride_duration), MAX(ride_duration), AVG(ride_duration)
FROM public.rides_cleaned;
