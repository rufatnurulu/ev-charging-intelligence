# SQL Methodology — EV Charging Intelligence

## 1. Project Overview

This document explains the SQL methodology used to transform the raw EV charging dataset into an analytical structure and answer the project's business questions.

**Business questions:**
- Should an idle fee be introduced?
- Which charging stations should be considered for expansion?
- When is charging demand highest?

**Technology:** PostgreSQL

**Dataset:** City of Palo Alto EV Charging Station Usage, July 2011 – December 2020.

---

## 2. Database Structure

The project follows a three-layer data pipeline:

`raw` → `staging` → `analytics`

| Layer | Purpose |
|---|---|
| raw | Stores the original imported dataset as text |
| staging | Contains deduplicated, cleaned and typed records |
| analytics | Provides calculated fields and views for analysis |

Keeping the original data separate from the cleaned data preserves the source and makes the transformation process easier to inspect.

---

## 3. Data Exploration

Before cleaning, the raw dataset was examined to understand its structure and identify potential quality issues.

The exploration included:

- Total record count.
- Distinct station names and event identifiers.
- Missing station names and start dates.
- Common date representations.
- Most frequently recorded stations.

SQL techniques included:
- `COUNT()` and `COUNT(DISTINCT ...)`
- `FILTER`
- `GROUP BY`
- `ORDER BY`
- `LIMIT`

The goal was to understand the dataset before making transformation decisions.

---

## 4. Duplicate Investigation

Duplicate analysis was performed in two stages.

### 4.1 Repeated event identifiers

The `plug_in_event_id` field was examined to identify repeated identifiers.

Repeated IDs were investigated using counts and comparisons of session attributes, including station, dates, energy and fee.

A repeated event ID was not automatically treated as an exact duplicate.

### 4.2 Exact duplicate records

Exact duplicates were identified by comparing all 33 raw columns.

The investigation identified four additional duplicate records.

The staging transformation uses:

```sql
SELECT DISTINCT *
FROM raw.charging_sessions;
```

This removes exact duplicate rows while retaining records that share an event ID but contain different values.

---

## 5. Data Quality Assessment

Missing values were checked across all 33 raw columns.

The checks treated the following as missing:
- SQL `NULL`
- Empty strings
- Whitespace-only strings

PostgreSQL features used:
- `CROSS JOIN LATERAL`
- `VALUES`
- `BTRIM()`
- `NULLIF()`
- Aggregate `FILTER`

The analysis also checked repeated event IDs separately from exact duplicate rows.

Missing user IDs were retained in the cleaned dataset because they do not invalidate session-level analysis. User-level analysis excludes records without a user ID where necessary.


### Session Duration Quality Check

Session duration was examined as part of the data quality assessment to
identify unusually long charging sessions.

A 24-hour threshold was applied to flag sessions that may distort
downstream analytical results. This is an analytical eligibility rule,
not a deletion rule.

The check is implemented in:

`sql/03_data_quality/02_session_duration_check.sql`

The SQL check performs two tasks:

- Calculates the number of cleaned sessions exceeding 24 hours and 100 hours.
- Returns the individual records exceeding the 24-hour threshold for inspection.

The validation produced the following results:

| Metric | Result |
|---|---:|
| Cleaned staging records | 259,411 |
| Missing duration values | 0 |
| Sessions exceeding 24 hours | 22 |
| Sessions exceeding 100 hours | 4 |
| Eligible sessions | 259,389 |

The four sessions exceeding 100 hours are included within the 22 sessions
exceeding 24 hours.

All 259,411 cleaned records remain in `staging.charging_sessions`.
The 22 flagged records are retained for traceability but excluded from
the analytical views used by the Power BI dashboard.

The `is_over_24h` flag in the analytical modeling layer provides a
consistent way to identify these records in downstream analysis.
---

## 6. Data Cleaning and Transformation

The staging table was created from the deduplicated raw data.

Main transformations:

### Date conversion

The source contains mixed date formats, including Excel serial date values and text-formatted dates.

A `CASE WHEN` expression distinguishes numeric serial values from text dates and converts them into timestamps.

### Duration conversion

Duration values were converted into PostgreSQL intervals, handling both numeric Excel-style day values and interval text.

### Numeric conversion

Energy and fee fields were converted into numeric types.

### Standardization

Station names were trimmed and inconsistent spacing around station identifiers was standardized.

These transformations produce a consistent staging table for subsequent analysis.

---

## 7. Analytical Data Modeling

The `analytics.sessions` view adds reusable analytical fields to the cleaned sessions.

Calculated fields include:

- `total_hours`
- `charging_hours`
- `idle_minutes`
- `start_hour`
- `month`
- `is_zero_energy`
- `is_over_24h`

Idle time is calculated as the difference between total session duration and charging time, with negative values prevented from producing negative idle minutes.

The `is_over_24h` flag makes it possible to consistently identify unusually long sessions in relevant analyses.

---

## 8. Business Analysis

The SQL analysis focuses on three main areas.

### 8.1 Idle fee scenarios

Four grace periods are evaluated: 15, 30, 60 and 120 minutes.

For each scenario, the analysis calculates:
- Affected sessions
- Percentage of affected sessions
- Excess idle hours beyond the grace period

Sessions longer than 24 hours are excluded from these scenario calculations.

`CROSS JOIN`, `VALUES`, aggregate `FILTER` and `GREATEST()` are used to evaluate the thresholds.

### 8.2 Station performance and occupancy

Stations are compared using:
- Session counts
- Number of observed ports
- Total energy delivered
- Estimated occupancy percentage

Occupancy is an approximation based on recorded session duration, observed ports and the period between the first and last recorded session.

It should not be interpreted as directly measured real-time utilization.

### 8.3 Charging demand and trends

The analysis examines:
- Sessions by hour
- Yearly session trends
- Monthly changes
- Energy and fee totals

This helps identify peak charging hours and changes in recorded usage over time.

---

## 9. Advanced SQL Techniques

The project applies several advanced SQL techniques.

| Technique | Application |
|---|---|
| CTEs (`WITH`) | Break multi-step analysis into readable stages |
| JOIN | Connect user cohorts with monthly activity |
| Window functions | Compare periods and calculate cumulative values |
| `LAG()` | Calculate previous-period values and changes |
| `RANK()` | Rank stations by energy delivered |
| `DENSE_RANK()` | Rank stations by sessions and energy |
| `SUM() OVER()` | Calculate cumulative totals and contribution shares |
| `NULLIF()` | Prevent division by zero |
| `DATE_TRUNC()` | Aggregate sessions by month |
| `EXTRACT()` | Derive time-based attributes |

### Cohort analysis

Users are assigned to cohorts based on their first recorded charging month.

Their activity in subsequent months is then examined to understand returning user activity.

Users without an available user ID are excluded from this user-level analysis.

---

## 10. Query Performance and Indexing

Query plans were inspected using:

```sql
EXPLAIN (ANALYZE, BUFFERS)
```

The project examines station-level aggregation and date-filtered monthly aggregation.

Indexes were created on frequently queried staging columns:

- `started_at`
- `station_name`
- `user_id`

`ANALYZE` was run after index creation to update planner statistics.

The project includes execution-plan inspection and indexing as performance practices; it does not claim a measured performance improvement without a documented before-and-after benchmark.

---

## 11. Power BI Analytical Views

Five SQL views provide structured data for the Power BI dashboard:

1. `analytics.kpi_summary` — overall performance indicators.
2. `analytics.monthly_trends` — monthly sessions, energy, fees and growth.
3. `analytics.station_performance` — station-level performance and rankings.
4. `analytics.idle_fee_scenarios` — grace-period scenario comparisons.
5. `analytics.hourly_demand` — charging activity by hour.

Separating these analytical views from dashboard presentation keeps the calculations in PostgreSQL and makes the results reusable.

---

## 12. Analytical Limitations

- Occupancy is estimated from historical session records and observed port counts.
- The dataset does not record drivers waiting for an available charger.
- Historical idle-fee scenarios do not predict how drivers would respond to an actual fee.
- Sessions longer than 24 hours are excluded from selected analyses to reduce the influence of unusually long records.
- The dataset ends in December 2020 and does not represent current charging demand.

All business recommendations should therefore be interpreted in the context of these limitations.

## Sessions Longer Than 24 Hours

The raw dataset contains 259,415 records. After removing 4 exact duplicate records, 259,411 records remain in `staging.charging_sessions`.

The modeling layer flags sessions whose `total_duration` exceeds `INTERVAL '24 hours'`. There are 22 such sessions, including 4 sessions longer than 100 hours. They remain in the cleaned staging table for traceability but are excluded from the analytical views used by the Power BI dashboard.

Therefore:
- Cleaned staging records: 259,411
- Sessions longer than 24 hours excluded from dashboard analysis: 22
- Eligible sessions used for dashboard analysis: 259,389

The Power BI Executive Overview reads its Total Sessions KPI from `analytics.kpi_summary`. The Station Performance page also applies a separate visual-level filter that hides stations with fewer than 100 sessions. That filter affects only the displayed station table, not the overall session eligibility count.

The Idle Fee Analysis page presents the 30-minute grace-period scenario as 52,907 affected sessions (20.4%) and approximately 87,000 excess idle hours. These figures describe a potential operational scenario and are not a revenue forecast.
