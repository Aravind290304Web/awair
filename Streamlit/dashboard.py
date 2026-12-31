import streamlit as st

st.title("AWAIR")
st.write("When is the best time to be outdoors in your city?")

# Get all the clean data (saved for 1 hour)
conn = st.connection("snowflake")
df = conn.query("SELECT * FROM awair.analytics.hourly_readings", ttl=3600)

# Add two helper columns
df["DAY"] = df["OBSERVED_AT"].dt.date
df["HOUR"] = df["OBSERVED_AT"].dt.hour

# City picker
city = st.selectbox("City", sorted(df["CITY"].unique()))
city_df = df[df["CITY"] == city]
st.caption(f"Data from {city_df['DAY'].min()} to {city_df['DAY'].max()}")

# Averages by hour and by day
hourly = city_df.groupby("HOUR")[["PM2_5", "TEMPERATURE_C"]].mean()
daily = city_df.groupby("DAY")["PM2_5"].mean()

# Summary numbers
col1, col2, col3, col4 = st.columns(4)
col1.metric("Cleanest hour", f"{hourly['PM2_5'].idxmin():02d}:00")
col2.metric("Most polluted hour", f"{hourly['PM2_5'].idxmax():02d}:00")
col3.metric("Average PM2.5", f"{city_df['PM2_5'].mean():.1f}")
col4.metric("Days above 60", int((daily > 60).sum()))
st.caption("PM2.5 is in µg/m³. 60 is India's 24-hour standard.")

st.subheader("PM2.5 by hour (lower is better)")
st.bar_chart(hourly["PM2_5"])

st.subheader("Daily average PM2.5")
st.line_chart(daily)

st.subheader("Temperature by hour (°C)")
st.line_chart(hourly["TEMPERATURE_C"])

st.subheader("How the cities compare (average PM2.5)")
st.bar_chart(df.groupby("CITY")["PM2_5"].mean())

st.caption("Based on model estimates from Open-Meteo.com, not street sensors.")