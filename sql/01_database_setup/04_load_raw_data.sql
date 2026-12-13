-- Run with psql from the project root folder
\copy raw.charging_sessions FROM 'data/raw/ChargePoint Data CY20Q4.csv' WITH (FORMAT csv, HEADER true)
