-- All columns are TEXT: types are applied later in staging
CREATE TABLE raw.charging_sessions (
    station_name TEXT, mac_address TEXT, org_name TEXT,
    start_date TEXT, start_time_zone TEXT,
    end_date TEXT, end_time_zone TEXT,
    transaction_date TEXT,
    total_duration TEXT, charging_time TEXT,
    energy_kwh TEXT, ghg_savings_kg TEXT, gasoline_savings_gallons TEXT,
    port_type TEXT, port_number TEXT, plug_type TEXT, evse_id TEXT,
    address_1 TEXT, city TEXT, state_province TEXT, postal_code TEXT, country TEXT,
    latitude TEXT, longitude TEXT,
    currency TEXT, fee TEXT,
    ended_by TEXT, plug_in_event_id TEXT,
    driver_postal_code TEXT, user_id TEXT, county TEXT,
    system_sn TEXT, model_number TEXT
);
