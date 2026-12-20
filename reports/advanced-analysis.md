# When and where should Divvy test annual membership offers?

**Chicago · 2025**  |  [Project overview](../README.md) · [Five PostgreSQL queries](../sql/08_advanced_analysis.sql)

Prepare a pilot before May and test it at stations with high casual traffic. May through September accounted for **1,401,266 casual rides**. Station traffic can guide site selection, but conversion requires a separate experiment.

## 10. March had the fastest growth, June the largest gain

Casual trips grew from 27,754 in February to 85,869 in March (+209.39%). The largest absolute increase came in June, with 109,456 additional trips over May. In September, casual volume fell 21.40% while member volume fell 0.69%. These comparisons use monthly totals, so month length matters.

## 11. The two top-ten lists had no stations in common

| Group | Leading departure station | Trips there | Trips at top ten |
|---|---|---:|---:|
| Casual | DuSable Lake Shore Dr & Monroe St | 31,326 | 202,821 |
| Member | Kingsbury St & Kinzie St | 31,208 | 214,214 |

The rankings group departures by station name. They show where trips began. They cannot establish whether a rider was commuting or visiting Chicago.

## 12. A quarter of named origins accounted for most casual traffic

| Station group by casual volume | Names | Casual trips | Share of named casual departures |
|---|---:|---:|---:|
| Highest | 474 | 1,465,135 | 93.49% |
| Second | 473 | 89,717 | 5.73% |
| Third | 473 | 11,630 | 0.74% |
| Lowest | 473 | 625 | 0.04% |

Of 1,999,497 casual trips, 432,390 lacked a departure station name. The highest group therefore represents **73.28% of all casual trips**. Check station operating dates and weekend demand before shortlisting pilot locations.

## 13. Both groups crossed halfway in July

| Cumulative share by month end | Casual | Member |
|---|---:|---:|
| April | 12.35% | 20.07% |
| June | 36.10% | 39.95% |
| July | 52.27% | 52.34% |
| September | 82.43% | 77.71% |
| December | 100% | 100% |

May through September accounted for **70.08%** of casual trips. This window uses end dates from the full 5,552,994-trip import. A single year provides a starting point for scheduling the test.

## 14. The median casual trip lasted 3.15 minutes longer

| Group | Trips | Mean | Q1 | Median | Q3 | IQR |
|---|---:|---:|---:|---:|---:|---:|
| Casual | 1,915,815 | 19.91 | 6.82 | 11.89 | 21.68 | 14.86 |
| Member | 3,484,222 | 12.18 | 5.21 | 8.74 | 14.67 | 9.46 |

All durations are in minutes. The median gap persists even though it is smaller than the 7.73-minute mean gap. The middle half of casual trips also spans a wider range. This comparison uses 5,400,037 trips lasting one minute through 24 hours after the estimated clock adjustment.

## Pilot design

Check the overlap of high-volume stations, weekends and the May–September window. Randomly assign eligible casual riders to receive an annual membership offer or the usual experience. Compare the percentage in each group purchasing a membership within 30 days. This requires linked rider, assignment and purchase records. The public trip data alone cannot measure conversion.
