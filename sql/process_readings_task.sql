--use accountadmin role to grant permission to sysadmin to run tasks
USE ROLE ACCOUNTADMIN;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE SYSADMIN;

USE ROLE SYSADMIN;

CREATE OR REPLACE TASK awair.analytics.process_readings
  WAREHOUSE = awair_wh
  SCHEDULE = 'USING CRON 0 8 * * * Asia/Kolkata'--8 am everyday
  WHEN SYSTEM$STREAM_HAS_DATA('awair.raw.readings_stream')--only when stream has data
AS
  MERGE INTO awair.analytics.hourly_readings AS t
  USING (
    SELECT * FROM awair.raw.readings_stream
    WHERE METADATA$ACTION = 'INSERT'
    QUALIFY ROW_NUMBER() OVER
      (PARTITION BY city, observed_at ORDER BY observed_at) = 1--only need unique rows
  ) AS s
  ON t.city = s.city AND t.observed_at = s.observed_at --ckecks both city and observed_at
  WHEN NOT MATCHED THEN INSERT VALUES
    (s.city, s.observed_at, s.temperature_2m, s.relative_humidity_2m,
     s.precipitation, s.pm2_5, s.pm10, s.us_aqi);

ALTER TASK awair.analytics.process_readings RESUME;
EXECUTE TASK awair.analytics.process_readings;
show tasks in account;

--checking
SELECT COUNT(*) FROM awair.analytics.hourly_readings;