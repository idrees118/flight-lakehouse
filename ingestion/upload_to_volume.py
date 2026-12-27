import os
from pathlib import Path

import requests
from dotenv import load_dotenv

load_dotenv()
host = os.environ["DATABRICKS_HOST"]
token = os.environ["DATABRICKS_TOKEN"]

# folder for files that are already sent
done = Path("data/uploaded")
done.mkdir(exist_ok=True)

for file_path in Path("data/raw").glob("*.json"):
    url = f"{host}/api/2.0/fs/files/Volumes/workspace/flights/raw/{file_path.name}"

    with open(file_path, "rb") as file:
        response = requests.put(
            url,
            headers={"Authorization": f"Bearer {token}"},
            params={"overwrite": "true"},
            data=file,
            timeout=120,
        )

    response.raise_for_status()
    print("Uploaded", file_path.name, response.status_code)

    # move it only after the upload worked
    file_path.rename(done / file_path.name)