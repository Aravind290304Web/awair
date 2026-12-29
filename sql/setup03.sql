USE ROLE SYSADMIN;
USE WAREHOUSE awair_wh;

--uploading CSV to the stage
PUT 'file://C:/path/to/file.csv' @awair.raw.landing;

LIST @awair.raw.landing;

--copying data from the stage into the table
COPY INTO awair.raw.readings
FROM @awair.raw.landing
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

--check
SELECT * FROM awair.raw.readings;