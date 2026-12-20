# Divvy Bike Share Analysis | Chicago 2025

**PostgreSQL · Power BI · DAX**  /  Independent portfolio project by Sümeyye Sertkaya

**When should Divvy test annual membership offers?** Casual rides averaged 6,852 per weekend day versus 4,610 per weekday. Members showed the opposite pattern. A summer weekend pilot is worth testing, subject to checking station-level demand and repeat use.

[Read the executive report](reports/Divvy-2025.pdf) · [Explore the SQL](sql/) · [Rebuild the dashboard](dashboard/README.md)

## Power BI Dashboard

An interactive three-page Power BI report exploring
rider behavior, seasonal trends and station performance.

- Executive Overview
- Rider Behavior
- Station & Route Analysis

[📊 Download Power BI Template (.pbit)](https://github.com/sumytsuki/divvy-bike-share-analysis/raw/refs/heads/main/dashboard/Divvy_Bike_Analysis.pbit)

> The template includes dashboard layouts, DAX measures
> and data model definitions. A PostgreSQL connection
> is required to load the underlying data.

## Executive overview

![Power BI overview of 5,400,037 trips across all months and bike types](screenshots/executive-overview.webp)

Members accounted for 64.52% of trips and casual riders for 35.48%. The average ride lasted 14.92 minutes. Duration screening retained 5,400,037 of the 5,552,994 imported trips. Each row represents one trip. Unique rider counts and membership conversions are unavailable.

[View the August electric bike filter test](screenshots/august-electric.webp) · Casual riders made 42.36% of the 486,329 matching trips.

## Rider behavior

![Hourly trends, weekday patterns and trip duration](screenshots/rider-behavior.webp)

The overall median was **9.68 minutes**, compared with a mean of 14.92. Both groups peaked at 5 pm. Members also showed a morning peak around 8 am.

## Stations and routes

![Ten most frequent endpoint pairs, five departure stations and Chicago map](screenshots/station-routes.webp)

The ten leading endpoint pairs accounted for **42,187 trips** across both groups. The leading pair started and ended at DuSable Lake Shore Dr & Monroe St (6,469 trips). Each route represents a start and end label, not a GPS trace.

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

## Advanced analysis

[Read the five findings and pilot design](reports/advanced-analysis.md) · [Run the SQL](sql/08_advanced_analysis.sql)

| Finding | Result |
|---|---|
| 10 · Monthly growth | Casual volume rose 209.39% in March. June added the most trips over the previous month (+109,456). |
| 11 · Station rankings | The two top-ten departure lists had no station names in common. |
| 12 · Station concentration | The busiest 474 origins by casual volume accounted for 93.49% of named casual departures and 73.28% of all casual trips. |
| 13 · Cumulative demand | Both groups passed 50% in July. May–September accounted for 70.08% of casual trips. |
| 14 · Typical duration | Median casual trips lasted 11.89 minutes versus 8.74 for members in the duration sample. |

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
| 08 | [Advanced analysis](sql/08_advanced_analysis.sql) | Growth, station ranks, volume quartiles, cumulative shares and duration percentiles |
| 09 | [Dashboard checks](sql/09_dashboard_validation.sql) | Reconcile cards, station identities, date boundaries and top routes |

## Reading the results

- The 5,552,994 loaded rides are grouped by end month for import reconciliation. A primary key protects stored IDs. It cannot reveal rows rejected at import.
- The duration sample contains 5,400,037 rides. It excludes 147,372 positive trips under one minute and 5,585 over 24 hours. Both boundary values are included. These thresholds are analytical choices.
- All 29 negative intervals fall within the [repeated Chicago hour on November 2](https://www.timeanddate.com/time/change/usa/chicago?year=2025). We add one hour to those intervals and flag them with dst_adjusted. Local timestamps lack UTC offsets. This estimate cannot resolve all clock-change effects.
- Weekday, hourly and seasonal reports use 5,399,984 filtered departures in 2025. The other 53 began in 2024. Daily means use dates observed within each group. Time bands use local departure hours.
- Station analysis retains missing destinations when the origin is known. Missing names affect 21.33% of starts and 22.39% of ends. The return comparison covers 3,661,559 trips with both IDs. Missing stations may bias the comparison. Endpoints cannot reveal the actual path.

### How station definitions change the results

| Screened trips | Start | End |
|---|---:|---:|
| Distinct IDs | 3,299 | 3,324 |
| Exact station names | 1,865 | 1,873 |
| Names after LOWER(TRIM(...)), matching dashboard counts | 1,863 | 1,871 |

Several names map to multiple IDs. The cards count names, so they cannot establish the number of physical sites. Exact station names matched on 158,549 trips, compared with 158,523 ID matches. Both rates round to 4.33% among 3,661,559 eligible trips under each definition. The dashboard uses names. The group comparison in query 06 uses IDs.

The dashboard shows 20.28% missing departure names after screening. The raw rate was 21.33%. For calendar-year charts, see the [date filter instructions](dashboard/README.md). [Divvy trip data](https://divvybikes.com/system-data) is the source for this independent analysis.
