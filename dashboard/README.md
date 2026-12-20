# Rebuild the three Power BI pages

1. Connect Power BI Desktop to PostgreSQL in Import mode. Choose public.rides_enriched and name the query Rides.
2. Exclude ride_id, started_at, ended_at, end_lat, end_lng, ride_duration and dst_adjusted. Keep station IDs as text, ride_date as a date, month, weekday number and hour as whole numbers, and minutes and coordinates as decimal numbers.
3. Create the 13 measures and three calculated columns from [measures.dax](measures.dax) individually. Sort ride_month_name by ride_month and season by Season Order.
4. For Executive Overview, use one card per overview measure. Plot Total Rides by month, bike type and season with member_casual as the legend. Use the same measure and legend for the donut. Add month and bike type dropdowns.

| Filter | Trips | Member | Casual | Mean minutes |
|---|---:|---:|---:|---:|
| All | 5,400,037 | 3,484,222 | 1,915,815 | 14.92 |
| August / Electric Bike | 486,329 | 280,318 | 206,011 | 14.22 |

The August test screenshot shows the August test with the numeric month selector before its label was updated. The unfiltered monthly calculation uses start month across the full duration sample, including 53 December 2024 departures. To compare calendar-year departures with SQL, filter ride_date to 2025. Expect 5,399,984 trips. The monthly import audit uses end month and all rows.

## Rider Behavior

Use cards for round trip rate, median minutes, weekend share and mean minutes. Plot ride count by hour and weekday, split by membership. Sort ride_day by ride_day_number. Compare daily averages and mean minutes by day_type. Daily averages count dates observed in each group. The supplied share and missing-rate measures use KEEPFILTERS to respect additional cross-filters.

## Station & Route Analysis

Count distinct nonblank station names. Return trips require both names and a match. Rank Route by Valid Route Rides (Top 10) and start_station_name by Named Station Rides (Top 5). Include both membership types. Sort by ride count descending. Map named origins using mean start_lat and start_lng per name, sized by Total Rides. Exclude blank names from the map. A marker approximates a departure location.

## Reconciliation

For calendar-year time charts only, apply a visual filter on ride_date from 2025-01-01 through 2025-12-31. Keep the overall cards on the full screened sample. Screenshots show both slicers set to All. Check the Filters pane to confirm individual date filters. The PBIX and original CSVs are excluded.
