# AWAIR: weather and air quality tracker

**When is the best time to be outdoors in your city?**

AWAIR collects hourly weather and air quality data for Kochi, Bengaluru and Delhi, processes it in Snowflake and shows the results in a Streamlit dashboard.

## Pipeline

```mermaid
flowchart LR
    A[Open-Meteo API] --> B[Python script] --> C[CSV file] --> D[Internal stage]
    D --> E[Raw table] --> F[Stream] --> G[Task] --> H[Clean table] --> I[Streamlit dashboard]
```

## Dashboard

![Summary numbers and PM2.5 by hour](streamlit/images/dashboard_1.png)

![Daily PM2.5 and temperature by hour](streamlit/images/dashboard_2.png)

![City comparison](streamlit/images/dashboard_3.png)

## Tech stack

Python, Snowflake (stages, `COPY INTO`, Streams, Tasks), SQL, Streamlit in Snowflake, Git

## How to run it

1. Install the requirements: `pip install -r requirements.txt`
2. Create a `data` folder, then fetch the data: `python fetch_data.py`
3. In Snowflake, run `sql/01_setup.sql` and `sql/02_raw_table.sql`.
4. In `sql/03_load_data.sql`, set the path to your CSV file and run it.
5. Run `sql/05_clean_and_stream.sql`, then `sql/06_task.sql`.
6. Create a Streamlit app in Snowflake with the code in `streamlit/streamlit_app.py`.

`sql/04_analysis.sql` is an optional query for the cleanest hours.

## Design choices

- **Stream and Task:** only new rows are processed.
- **`MERGE`:** the same city and hour is not added twice.
- **Cost control:** an X-Small warehouse that suspends after 60 seconds.

## Limitations

- The data comes from model estimates, not street sensors.
- About a month of history cannot show seasonal patterns.
- Fetching and loading are still manual. The Task only processes data already in Snowflake.

## Next steps

- Automate the daily fetch and load with GitHub Actions
- Add more cities

Weather data by [Open-Meteo.com](https://open-meteo.com/)