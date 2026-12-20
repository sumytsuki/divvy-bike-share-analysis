-- Read-only. Compare with unfiltered cards. A difference flags a check, not a row to delete.
WITH k AS (
  SELECT count(*) AS n,
    count(*) FILTER (WHERE member_casual='member') AS m,
    count(*) FILTER (WHERE member_casual='casual') AS c,
    round(avg(ride_duration_minutes),2) AS mean_min,
    round((percentile_cont(0.5) WITHIN GROUP (ORDER BY ride_duration_minutes))::numeric,2) AS median_min,
    round(100.0*count(*) FILTER (WHERE day_type='Weekend')/nullif(count(*),0),2) AS weekend,
    round(100.0*count(*) FILTER (WHERE start_station_name IS NULL)/nullif(count(*),0),2) AS missing,
    count(DISTINCT lower(trim(start_station_name))) AS starts,
    count(DISTINCT lower(trim(end_station_name))) AS ends,
    count(*) FILTER (WHERE start_station_name IS NOT NULL AND end_station_name IS NOT NULL) AS pairs,
    count(*) FILTER (WHERE start_station_name=end_station_name) AS same_name,
    count(*) FILTER (WHERE start_station_id=end_station_id) AS same_id
  FROM public.rides_enriched
)
SELECT metric, actual, expected, actual=expected AS passed
FROM k CROSS JOIN LATERAL (VALUES
 ('Trips',n,5400037),('Members',m,3484222),('Casual',c,1915815),
 ('Mean minutes',mean_min,14.92),('Median minutes',median_min,9.68),
 ('Weekend %',weekend,28.28),('Missing origin %',missing,20.28),
 ('Start names',starts,1863),('End names',ends,1871),
 ('Complete names',pairs,3661559),('Same name',same_name,158549),
 ('Same ID',same_id,158523),('Same name %',round(100.0*same_name/nullif(pairs,0),2),4.33)
) AS checks(metric,actual,expected);

-- Compare exact labels and distinct IDs before normalization.
SELECT count(DISTINCT start_station_name) AS start_names,
       count(DISTINCT start_station_id) AS start_ids,
       count(DISTINCT end_station_name) AS end_names,
       count(DISTINCT end_station_id) AS end_ids
FROM public.rides_enriched;

SELECT start_station_name, count(DISTINCT start_station_id) AS ids
FROM public.rides_enriched WHERE start_station_name IS NOT NULL
GROUP BY 1 HAVING count(DISTINCT start_station_id)>1 ORDER BY 2 DESC,1 LIMIT 10;

SELECT extract(year FROM started_at) AS start_year,
       extract(year FROM ended_at) AS end_year, count(*) AS trips
FROM public.rides_enriched GROUP BY 1,2 ORDER BY 1,2;

-- All rider types. Compare with the Power BI route table, not the casual-only ranking in 06.
WITH top_routes AS (
 SELECT lower(trim(start_station_name)) AS origin, lower(trim(end_station_name)) AS destination,
        count(*) AS rides, sum(ride_duration_minutes) AS minutes
 FROM public.rides_enriched
 WHERE start_station_name IS NOT NULL AND end_station_name IS NOT NULL
 GROUP BY 1,2 ORDER BY 3 DESC,1,2 LIMIT 10
)
SELECT origin,destination,rides,round(minutes/rides,2) AS avg_min,
       sum(rides) OVER () AS top_ten_rides,
       round(sum(minutes) OVER () / sum(rides) OVER (),2) AS weighted_avg_min
FROM top_routes ORDER BY rides DESC,origin,destination;
