# Palo Alto EV Charging Analysis

An end-to-end data analytics project exploring public EV charging sessions in Palo Alto, California, from July 2011 to December 2020. The project uses PostgreSQL for data preparation and business analysis, and Power BI for interactive visualization.

## Business Question

**Should an idle fee be introduced, and which charging stations should be expanded?**

## Tools & Technologies

- **Database:** PostgreSQL
- **Data Visualization:** Microsoft Power BI
- **Query Language:** SQL
- **Analysis:** Data cleaning, exploratory analysis, business analysis, cohort analysis, window functions, query optimization

## Dataset

[City of Palo Alto – EV Charging Station Usage (July 2011 – December 2020)](https://data.paloalto.gov/datasets/194693/electric-vehicle-charging-station-usage-july-2011-dec-2020/)

- Raw records: 259,415
- Records after cleaning: 259,411
- Charging stations: 46

The original raw dataset is not included in this repository.

## Data Pipeline

`raw` → `staging` → `analytics`

- **Raw:** Original data loaded into PostgreSQL.
- **Staging:** Cleaned and typed data.
- **Analytics:** Views and analytical queries prepared for business analysis and Power BI.

Key data preparation steps:
- Removed 4 exact duplicate records.
- Converted mixed date formats, including Excel serial dates.
- Applied appropriate data types.
- Standardized station names.
- Performed missing-value and data-quality checks.

## SQL Methodology

The SQL workflow, analytical techniques, data quality checks, transformation decisions, and performance considerations are documented in the [SQL Methodology](documentation/SQL_METHODOLOGY.md).

## Power BI Dashboard

The interactive Power BI dashboard presents the analysis across four pages.

### 1. Executive Overview

![Executive Overview](screenshots/01-executive-overview.jpeg)

### 2. Station Performance

![Station Performance](screenshots/02-station-performance.jpeg)

### 3. Idle Fee Analysis

![Idle Fee Analysis](screenshots/03-idle-fee-analysis.jpeg)

### 4. Charging Trends

![Charging Trends](screenshots/04-charging-trends.jpeg)

The Power BI report file is available at [`dashboard/EV_Charging_Intelligence.pbix`](dashboard/EV_Charging_Intelligence.pbix).

## Key Findings

- 20.4% of sessions remained plugged in for more than 30 minutes after charging ended; 12.1% exceeded 60 minutes. Sessions longer than 24 hours were excluded from this analysis.
- Idle time beyond a 30-minute grace period accounts for approximately 87,000 hours.
- Highest estimated station occupancy:
  - WEBSTER #1: 41.9%
  - MPL #6: 39.4%
  - WEBSTER #2: 37.4%
  - HAMILTON #2: 36.8%
- Charging sessions peak at 11:00, with a secondary peak at 18:00.
- Recorded sessions decreased from 47,731 in 2019 to 20,097 in 2020 (-58%).

## Business Recommendations

1. Pilot an idle fee with a 30-minute grace period at the four highest-occupancy stations and compare idle time before and after implementation.
2. Review these stations first when considering additional charging ports.
3. Monitor charging demand by hour and station to support operational planning.

These recommendations are based on historical usage patterns, not a forecast of future demand or idle-fee revenue.

## Limitations

- Occupancy is approximate. It uses the ports observed in the dataset and the period between the first and last recorded sessions, averaged over 24 hours.
- The dataset does not capture drivers waiting for chargers or how they might respond to an idle fee.
- The decrease in 2020 coincides with the COVID-19 pandemic; its cause was not independently tested.
- The dataset ends in December 2020 and does not represent current market conditions.

## Repository Structure

```text
ev-charging-intelligence/
├── dashboard/
│   └── EV_Charging_Intelligence.pbix
├── data/
├── documentation/
├── python/
├── screenshots/
│   ├── 01-executive-overview.jpeg
│   ├── 02-station-performance.jpeg
│   ├── 03-idle-fee-analysis.jpeg
│   └── 04-charging-trends.jpeg
├── sql/
└── README.md
```
