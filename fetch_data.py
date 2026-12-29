#awair STEP 1:- save yesterday's hourly weather and air quality to a CSV
#CSV will be placed in Snowflake's Internal Stage
import csv
from datetime import date, timedelta

import requests

CITIES = {
    "Kochi": (9.93, 76.27),
    "Bengaluru": (12.97, 77.59),
    "Delhi": (28.61, 77.21),
}

WEATHER_URL = "https://api.open-meteo.com/v1/forecast"
AIR_URL = "https://air-quality-api.open-meteo.com/v1/air-quality"

WEATHER_FIELDS = ["temperature_2m", "relative_humidity_2m", "precipitation"]
AIR_FIELDS = ["pm2_5", "pm10", "us_aqi"]

def get_hourly(url, lat, lon, fields):#returns a dictionary
    params = {
        "latitude": lat,
        "longitude": lon,
        "hourly": ",".join(fields),
        "past_days": 1,
        "forecast_days": 0,
        "timezone": "Asia/Kolkata",
    }
    response = requests.get(url, params=params, timeout=30)#retrieving data
    response.raise_for_status()
    return response.json()["hourly"]#text to dictionary

def main(): 
    rows = []
    for city, (lat, lon) in CITIES.items():#city name & coordinates
        weather = get_hourly(WEATHER_URL, lat, lon, WEATHER_FIELDS)#dictionary
        air = get_hourly(AIR_URL, lat, lon, AIR_FIELDS)#dictionary
        #match the two responses by timestamp, not by position
        air_by_time = {
            t: [air[f][i] for f in AIR_FIELDS] for i, t in enumerate(air["time"])
        }
        for i, t in enumerate(weather["time"]):
            weather_values = [weather[f][i] for f in WEATHER_FIELDS]
            air_values = air_by_time.get(t, [None] * len(AIR_FIELDS))
            rows.append([city, t] + weather_values + air_values)#actual data

    #saving to a CSV
    filename = f"data/awair_{date.today() - timedelta(days=1)}.csv"
    with open(filename, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["city", "observed_at"] + WEATHER_FIELDS + AIR_FIELDS)#header
        writer.writerows(rows)#data

    print(f"Saved {len(rows)} rows to {filename}")

if __name__ == "__main__":
    main()