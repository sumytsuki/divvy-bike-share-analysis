# Rebuild the Executive Overview

1. Connect Power BI Desktop to PostgreSQL in Import mode. Choose public.rides_enriched and name the query Rides.
2. Exclude ride_id, started_at, ended_at, end_lat, end_lng, ride_duration and dst_adjusted. Keep station IDs as text, ride_date as a date, month, weekday number and hour as whole numbers, and minutes and coordinates as decimal numbers.
3. Create the four measures and two calculated columns from [measures.dax](measures.dax) individually. Sort ride_month_name by ride_month and season by Season Order.
4. Use one card per measure. Plot Total Rides by month, bike type and season with member_casual as the legend. Use the same measure and legend for the donut. Add month and bike type dropdowns.

| Filter | Trips | Member | Casual | Mean minutes |
|---|---:|---:|---:|---:|
| All | 5,400,037 | 3,484,222 | 1,915,815 | 14.92 |
| August / Electric Bike | 486,329 | 280,318 | 206,011 | 14.22 |

The screenshot shows the August test with the numeric month selector before its label was updated. The monthly chart uses start month across the full duration sample, including 53 December 2024 departures. To compare calendar-year departures with SQL, filter ride_date to 2025. Expect 5,399,984 trips. The monthly import audit uses end month and all rows.
