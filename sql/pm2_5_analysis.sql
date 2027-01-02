USE ROLE SYSADMIN;
USE WAREHOUSE awair_wh;

--analysis
SELECT city,
       HOUR(observed_at)    AS hour_of_day,
       ROUND(AVG(pm2_5), 1) AS avg_pm2_5
FROM awair.raw.readings
GROUP BY city, hour_of_day
ORDER BY city, avg_pm2_5;