import json
from pathlib import Path

import requests

URL = "https://opensky-network.org/api/states/all"

response = requests.get(URL, timeout=30)
response.raise_for_status()   # stop if the request failed
data = response.json()        # convert the API answer to a Python dictionary

folder = Path("data/raw")
folder.mkdir(parents=True, exist_ok=True)   # create if missing

file_path = folder / f"states_{data['time']}.json"

with open(file_path, "w") as file:
    json.dump(data, file)     # write the data into the file

print("Saved", len(data["states"]), "aircraft to", file_path)