# EV Charging Intelligence

End-to-end PostgreSQL analysis of public EV charging sessions in Palo Alto, California (July 2011 - December 2020).

## Business Question

Should an idle fee be introduced, and which stations should be expanded?

## Data

[City of Palo Alto EV Charging Station Usage](https://data.paloalto.gov/datasets/194693/electric-vehicle-charging-station-usage-july-2011-dec-2020/): 259,415 raw rows, 259,411 after cleaning. The raw file is not stored in this repository.

## Pipeline

`raw` (text, as loaded) -> `staging` (cleaned, typed) -> `analytics` (view for analysis)

Cleaning steps: removed 4 exact duplicate rows, converted mixed date formats (including Excel serial numbers), applied data types, standardized station names.

## Key Findings

- 20.4% of sessions stayed plugged in more than 30 minutes after charging ended; 12.1% more than 60 minutes (sessions over 24h excluded).
- Idle time beyond a 30-minute grace period adds up to about 87,000 hours.
- Highest occupancy: WEBSTER #1 (41.9%), MPL #6 (39.4%), WEBSTER #2 (37.4%), HAMILTON #2 (36.8%).
- Sessions peak at 11:00, with a second peak at 18:00.
- Sessions fell from 47,731 in 2019 to 20,097 in 2020 (-58%).

## Recommendations

1. Pilot an idle fee with a 30-minute grace period at the four highest-occupancy stations, and compare idle time before and after.
2. Review those four stations first for additional ports.

## Limitations

- Occupancy is approximate: it uses ports seen in the data and the first and last session dates, averaged over 24 hours.
- The data does not show drivers waiting, or how they would react to a fee.
- The 2020 drop coincides with the COVID-19 pandemic; the cause was not tested.
- The data ends in 2020 and does not describe the current market.
