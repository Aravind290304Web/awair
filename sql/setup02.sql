USE ROLE SYSADMIN;

--raw table to store csv data
CREATE TABLE IF NOT EXISTS awair.raw.readings (
  city                 VARCHAR,        
  observed_at          TIMESTAMP_NTZ,  
  temperature_2m       FLOAT,          
  relative_humidity_2m FLOAT,
  precipitation        FLOAT,
  pm2_5                FLOAT,
  pm10                 FLOAT,
  us_aqi               NUMBER          
);