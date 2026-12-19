# Divvy Bike Share Analysis | Chicago 2025

**PostgreSQL · Power BI · DAX**  /  Independent portfolio project by Sümeyye Sertkaya

**When should Divvy test annual membership offers?** Casual rides averaged 6,852 per weekend day versus 4,610 per weekday. Members showed the opposite pattern. A summer weekend pilot is worth testing, subject to checking station-level demand and repeat use.

[Read the one-page report](reports/Divvy-2025.pdf) · [Explore the SQL](sql/) · [Rebuild the dashboard](dashboard/README.md)

## Executive overview

![Power BI overview of 5,400,037 trips across all months and bike types](screenshots/executive-overview.webp)

Members accounted for 64.52% of trips and casual riders for 35.48%. The average ride lasted 14.92 minutes. Duration screening retained 5,400,037 of the 5,552,994 imported trips. Each row represents one trip. Unique rider counts and membership conversions are unavailable.

[View the August electric bike filter test](screenshots/august-electric.webp) · Casual riders made 42.36% of the 486,329 matching trips.

## Findings from the 2025 import

| Question | Result | Population |
|---|---|---|
| How large is casual usage? | 1,999,497 casual rides (36.01%) and 3,553,497 member rides (63.99%) | All rides |
| How long is a ride? | Casual trips averaged 19.91 minutes versus 12.18 for members | Duration sample |
| Which bikes were used? | Electric bikes accounted for 66.36% of casual rides and 64.11% of member rides | All rides |
| When did demand peak? | August led in casual volume (337,738). June led in casual share (43.02%) | End month, all rides |
| How did weekends differ? | Daily casual volume rose 48.6% versus weekdays. Member volume fell 23.4% | 2025 departures, duration sample |
| Which hour was busiest? | Both groups peaked at 17:00. Casual share peaked at 02:00 | 2025 departures, duration sample |
| How seasonal was usage? | Summer accounted for 47.54% of casual trips and 35.96% of member trips | 2025 departures, duration sample |
| Where did casual rides start? | DuSable Lake Shore Dr & Monroe St led with 31,326. The top ten stations recorded 202,821 combined | All rides with a named origin |
| How common were returns? | Seven of the ten busiest casual pairs shared a station name at both ends. Across eligible trips, 8.15% of casual rides and 2.20% of member rides returned to the same station ID | Duration sample with known endpoints |

## Decision to test

Test a membership offer on summer weekends at high-volume stations. First check whether these patterns coincide by station, day and hour. Randomly assign eligible riders to an offer or control group and compare 30-day paid membership conversion. This requires separate exposure and subscription data. Travel purpose, residency and likely conversion cannot be inferred from station names.

## Run in DataGrip

**Existing database** — If public.rides and both views already exist, run [07_validation.sql](sql/07_validation.sql) first. Review any false checks before using the reports. Skip setup and import.

**New database** — Create a database named divvy_analysis, connect to it and confirm the result of SELECT current_database(). Use the [Divvy data portal](https://divvybikes.com/system-data) to download January through December 2025. Review the linked data license before use. This repository excludes the source files.

| Step | File | Purpose |
|---|---|---|
| 01 | [Table](sql/01_create_table.sql) | Create public.rides. Import each of the 12 CSVs once into this existing table with headers, comma delimiters and empty fields mapped to NULL. Skip macOS metadata files. |
| 02 | [Quality](sql/02_data_quality.sql) | Check counts, missing values, duplicates and duration anomalies. Compare source row counts and DataGrip import errors before accepting the load. |
| 03 | [Views](sql/03_analysis_views.sql) | Create rides_cleaned and rides_enriched once, in order. Raw rows remain intact. |
| 04 | [Customers](sql/04_customer_analysis.sql) | Ride share, mean duration and bike mix |
| 05 | [Time](sql/05_time_analysis.sql) | Months, day types, hours and seasons |
| 06 | [Stations and routes](sql/06_station_and_route_analysis.sql) | Named origins, endpoint pairs and station ID returns |
| 07 | [Validation](sql/07_validation.sql) | Compare five counts with the reported snapshot and inspect duration statistics |

## Reading the results

- The 5,552,994 loaded rides are grouped by end month for import reconciliation. A primary key protects stored IDs. It cannot reveal rows rejected at import.
- The duration sample contains 5,400,037 rides. It excludes 147,372 positive trips under one minute and 5,585 over 24 hours. Both boundary values are included. These thresholds are analytical choices.
- All 29 negative intervals fall within the [repeated Chicago hour on November 2](https://www.timeanddate.com/time/change/usa/chicago?year=2025). We add one hour to those intervals and flag them with dst_adjusted. Local timestamps lack UTC offsets. This estimate cannot resolve all clock-change effects.
- Weekday, hourly and seasonal reports use 5,399,984 filtered departures in 2025. The other 53 began in 2024. Daily means use dates observed within each group. Time bands use local departure hours.
- Station analysis retains missing destinations when the origin is known. Missing names affect 21.33% of starts and 22.39% of ends. The return comparison covers 3,661,559 trips with both IDs. Missing stations may bias the comparison. Endpoints cannot reveal the actual path.
