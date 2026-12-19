-- Connect to divvy_analysis before running this file.
-- On a new server, run CREATE DATABASE divvy_analysis separately first.
SELECT current_database();

-- One row represents one ride. Preserve CSV column order for import.
CREATE TABLE IF NOT EXISTS public.rides (
    ride_id VARCHAR PRIMARY KEY,
    rideable_type VARCHAR,
    started_at TIMESTAMP,
    ended_at TIMESTAMP,
    start_station_name TEXT,
    start_station_id VARCHAR,
    end_station_name TEXT,
    end_station_id VARCHAR,
    start_lat DOUBLE PRECISION,
    start_lng DOUBLE PRECISION,
    end_lat DOUBLE PRECISION,
    end_lng DOUBLE PRECISION,
    member_casual VARCHAR
);
-- Import each 2025 CSV once into this existing table before step 02.
