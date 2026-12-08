"""Run ATS Jobs Feed (Greenhouse, Lever & Ashby) and print the jobs it returns.

pip install apify-client
APIFY_TOKEN=... python python_example.py
"""
import os

from apify_client import ApifyClient

client = ApifyClient(os.environ["APIFY_TOKEN"])

run_input = {
    "companies": [
        "https://boards.greenhouse.io/airbnb",
        "https://jobs.lever.co/palantir",
        "ramp",  # bare name: the actor checks all three ATSs and keeps the biggest board
    ],
    "keywords": ["engineer"],
    "locations": ["New York", "Remote"],
    "maxJobsPerCompany": 5,
    "includeDescription": False,
    # True: return only jobs not returned by earlier runs. Direct API runs share one memory.
    "onlyNew": False,
}

# Starts the run and waits for it to finish.
run = client.actor("duongtuanvu1111/ats-jobs-feed").call(run_input=run_input)

for job in client.dataset(run["defaultDatasetId"]).iterate_items():
    remote = " [remote]" if job["remote"] else ""
    pay = f" | {job['compensation']}" if job["compensation"] else ""  # null for Greenhouse
    print(f"{job['company']} ({job['ats']}): {job['title']} - {job['location']}{remote}{pay}")
    print(f"    posted {job['postedAt']}  {job['url']}")
