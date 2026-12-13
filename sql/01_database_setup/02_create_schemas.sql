-- Run while connected to "ev_charging_analytics"
CREATE SCHEMA raw;        -- Source data, loaded as is
CREATE SCHEMA staging;    -- Cleaning and type conversion
CREATE SCHEMA analytics;  -- Analysis-ready tables and views
