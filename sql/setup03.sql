USE ROLE SYSADMIN;
USE WAREHOUSE awair_wh;

--uploading CSV to the stage
--PUT 'file://C:/path/to/file.csv' @awair.raw.landing;

--replacing old with new
PUT 'file://C:/path/to/file.csv' @awair.raw.landing OVERWRITE = TRUE;

LIST @awair.raw.landing;

--removing the initial rows
TRUNCATE TABLE awair.raw.readings;

--copying data from the stage into the raw table
COPY INTO awair.raw.readings
FROM @awair.raw.landing/awair_2026-12-28.csv.gz
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

--check
SELECT * FROM awair.raw.readings;

SELECT city, COUNT(*) AS row_count
FROM awair.raw.readings
GROUP BY city;