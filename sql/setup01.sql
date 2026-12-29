--using sysadmin
USE ROLE SYSADMIN;

--project warehouse
CREATE WAREHOUSE IF NOT EXISTS awair_wh
  WAREHOUSE_SIZE = 'XSMALL'     
  AUTO_SUSPEND = 60             
  AUTO_RESUME = TRUE            
  INITIALLY_SUSPENDED = TRUE;   

--project database
CREATE DATABASE IF NOT EXISTS awair;

--schemas
CREATE SCHEMA IF NOT EXISTS awair.raw;        
CREATE SCHEMA IF NOT EXISTS awair.analytics;  

--stage to upload csv data
CREATE STAGE IF NOT EXISTS awair.raw.landing;

SHOW WAREHOUSES LIKE 'awair%';
SHOW SCHEMAS IN DATABASE awair;
SHOW STAGES IN SCHEMA awair.raw;