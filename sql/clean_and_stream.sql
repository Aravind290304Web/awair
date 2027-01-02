USE ROLE SYSADMIN;
USE WAREHOUSE awair_wh;

--cleaned table 
CREATE TABLE IF NOT EXISTS awair.analytics.hourly_readings (
  city          VARCHAR,
  observed_at   TIMESTAMP_NTZ,
  temperature_c FLOAT,
  humidity_pct  FLOAT,
  rain_mm       FLOAT,
  pm2_5         FLOAT,
  pm10          FLOAT,
  us_aqi        NUMBER
);

--stream data will be merged to hourly_readings using the task
CREATE STREAM IF NOT EXISTS awair.raw.readings_stream
  ON TABLE awair.raw.readings
  SHOW_INITIAL_ROWS = TRUE;

SELECT COUNT(*) FROM awair.raw.readings_stream;

--checking latest rows
SELECT DATE(observed_at) AS day, COUNT(*) AS row_count
FROM awair.analytics.hourly_readings
GROUP BY day
ORDER BY day DESC
LIMIT 5;