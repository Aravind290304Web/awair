#upload yesterday's CSV to Snowflake and load it into the raw table
import os
from datetime import date, timedelta
from pathlib import Path

import snowflake.connector

#the same file name that fetch_data.py creates
csv_file = Path(f"data/awair_{date.today() - timedelta(days=1)}.csv").resolve()

#the bot's private key: by default, the one in your user folder
key_file = os.environ.get(
    "SNOWFLAKE_PRIVATE_KEY_FILE", str(Path.home() / "rsa_key.p8")
)

#sign in as the bot
conn = snowflake.connector.connect(
    account=os.environ["SNOWFLAKE_ACCOUNT"],
    user="awair_bot",
    authenticator="SNOWFLAKE_JWT",
    private_key_file=key_file,
    role="awair_loader",
    warehouse="awair_wh",
)

try:
    cur = conn.cursor()

    #upload the file to the stage
    cur.execute(
        f"PUT 'file://{csv_file.as_posix()}' @awair.raw.landing OVERWRITE = TRUE"
    )

    #copy that file into the raw table
    cur.execute(
        f"COPY INTO awair.raw.readings "
        f"FROM @awair.raw.landing/{csv_file.name}.gz "
        f"FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1)"
    )
    print(cur.fetchall())
finally:
    conn.close()