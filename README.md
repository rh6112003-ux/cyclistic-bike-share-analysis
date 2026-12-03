# Cyclistic Bike-Share Case Study
**Google Data Analytics Professional Certificate — Capstone**
*Raul Hernandez Reyes · Tools: Google BigQuery (SQL), Tableau Public, Kaggle*

📊 **[Interactive Tableau Dashboard](https://public.tableau.com/app/profile/raul.hernandez.reyes/viz/CyclisticBikeShareAnalysis_17963185944210/CyclisticDashboard)** · 📁 **[Dataset on Kaggle](https://www.kaggle.com/datasets/raulhernandezz/google-capstone-project)** · 💻 **[SQL Queries](sql/cyclistic_analysis.sql)**

![Dashboard](Cyclistic%20Dashboard.png)

---

## 1. Ask — Business Task
Cyclistic, a Chicago bike-share company, has found that annual members are much more profitable than casual riders. The marketing team wants to convert casual riders into members.

**Business task:** Analyze 2025 trip data to find out **how annual members and casual riders use Cyclistic bikes differently**. Then use those differences to recommend marketing strategies that convert casual riders into annual members.

**Stakeholders:** Lily Moreno (Director of Marketing), the Cyclistic marketing analytics team and the Cyclistic executive team.

---

## 2. Prepare — Data Sources
- **Source:** Divvy trip data (used here as "Cyclistic"), made public by Motivate International Inc. under the [Divvy Data License Agreement](https://divvybikes.com/data-license-agreement).
- **Period:** 13 monthly CSV files (Dec 2024 – Dec 2025), about 1.41 GB in total. The analysis is filtered to **calendar year 2025**.
- **Structure:** one row per trip, with 13 columns: `ride_id`, `rideable_type`, `started_at`, `ended_at`, start/end station names and IDs, start/end lat/lng and `member_casual`.
- **ROCCC check:** **R**eliable and **O**riginal (first-party operator data), **C**omprehensive (every trip), **C**urrent (2025) and **C**ited (public license).
- **Limitations:**
  - There is no rider ID because personal data is protected. Trips can't be linked to individual riders, so we can't tell how many unique casual riders there are or how often each one rides.
  - About 16% of trips are missing start station names (in the Dec 2024 file, for example), which is mostly e-bikes that were docked outside stations.

---

## 3. Process — Cleaning & Transformation
**Tool:** Google BigQuery. The full year is too large for spreadsheets (millions of rows), and SQL makes every step reproducible.

Steps:
1. Uploaded the 13 monthly CSVs to BigQuery and combined them into one table, `cyclistic.all_tripdata`, using `UNION ALL`.
2. **Found and removed duplicate trips.** Comparing `COUNT(*)` with `COUNT(DISTINCT ride_id)` by month showed that November 2025 had been loaded twice: there were 713,012 rows but only 356,512 unique rides. October also had 128 duplicates. I rebuilt the table with `QUALIFY ROW_NUMBER() OVER (PARTITION BY ride_id …) = 1` to keep one row per ride (`all_tripdata_clean`).
3. Calculated ride length in minutes with `TIMESTAMP_DIFF(ended_at, started_at, MINUTE)`.
4. **Removed invalid trips:** rides **under 1 minute** (false starts and re-docks) and **over 1,440 minutes / 24 hours** (lost or stolen bikes, or system errors).
5. Filtered to trips that started in **2025**.
6. Derived `day_of_week` with `FORMAT_DATE('%A', …)` and `month` with `FORMAT_DATE('%Y-%m', …)`.

All queries are in [`sql/cyclistic_analysis.sql`](sql/cyclistic_analysis.sql).

---

## 4. Analyze — Summary of Findings
| Metric | Casual | Member |
|---|---|---|
| Total rides (2025, cleaned) | ~1.9M (35%) | ~3.5M (65%) |
| Avg ride length | **19.4 min** | **11.7 min** |
| Avg ride, classic bike | 29 min | 13 min |
| Avg ride, electric bike | 14 min | 11 min |
| Busiest day | Saturday | Thursday |
| Peak month | August | August |

*Total after cleaning: 5,399,955 rides.*

**Key insights**
1. **Members ride more often, and casual riders ride longer.** Casual riders' trips are about **66% longer** on average (19.4 vs. 11.7 min), which suggests leisure use. Members make short, regular trips that look like commuting.
2. **Members ride on weekdays and casual riders ride on weekends.** Member rides peak midweek (around 560K on Thursday) and fall on weekends. Casual rides are lowest Mon–Wed (around 215K) and climb to their peak on Saturday (around 400K).
3. **Both groups prefer electric bikes,** but casual riders on *classic* bikes take by far the longest rides (29 min, more than double any other group).
4. **Both groups ride most in summer, but casual demand rises and falls more sharply.** Rides climb from March, peak in August and fall steeply after October. Casual riders go from about 20K rides a month in winter to about 325K in August.

---

## 5. Share — Visualizations
| Chart | Takeaway |
|---|---|
| Members Make Up the Majority of Users | 3.5M member rides vs. 1.9M casual |
| Casual Riders' Sessions Last Longer | 19.4 vs. 11.7 min average |
| Weekday vs. Weekend Usage | Members commute; casual riders ride on weekends |
| Ride Totals by Bike Type | Electric is the top choice for both groups |
| 2025 Trend Line | Casual demand peaks in summer |
| Avg Ride by Bike Type | Casual + classic = the longest rides |

👉 **[View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/raul.hernandez.reyes/viz/CyclisticBikeShareAnalysis_17963185944210/CyclisticDashboard)**

---

## 6. Act — Top 3 Recommendations
1. **Launch a summer and weekend conversion campaign.** Casual demand peaks on Saturdays and from May to August. Run membership promotions such as a discounted first month or a "Summer Pass → Annual" upgrade in that window, aimed at weekend riders.
2. **Market the savings on long rides.** Casual riders average 19.4 minutes per trip, and 29 minutes on classic bikes, so pay-per-ride pricing costs them the most. After each casual ride, send an in-app or email message such as *"A member would have saved $X on this ride."*
3. **Use e-bikes as the membership hook.** Electric bikes are casual riders' first choice. Offer members-only e-bike perks, such as reduced per-minute e-bike rates or free unlock fees, and promote them through the app and social media.

**Next steps / additional data**
- Pricing data, to calculate exact savings for each casual rider
- An anonymized rider ID, to find frequent casual riders who are the best conversion targets
- Survey data on why casual riders haven't bought a membership
