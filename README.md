# ats-jobs-feed-examples

Examples for calling the [ATS Jobs Feed](https://apify.com/duongtuanvu1111/ats-jobs-feed) Apify actor (Greenhouse, Lever & Ashby Jobs Scraper) from your own code and automation tools.

The actor takes a list of companies and returns one row per open job:

- it detects whether each company hires through Greenhouse, Lever or Ashby (or uses the board URL you give),
- it reads the official public job board API of that ATS (no browser, no proxies, no login),
- every job has the same fields: `title`, `company`, `department`, `team`, `location`, `allLocations`, `remote`, `employmentType`, `compensation`, `postedAt`, `updatedAt`, `url`, `applyUrl`, `descriptionMarkdown` and more,
- with `onlyNew: true` it returns only jobs that earlier runs did not return, so a daily schedule becomes a feed of new postings.

This repo contains only examples. The actor itself runs on Apify.

## Quick start

1. Create a free Apify account and copy your API token from **Console > Settings > API & Integrations**.
2. Export it. Never commit it.

   ```bash
   export APIFY_TOKEN=your_token_here
   ```

3. Run one of the examples:

   ```bash
   ./examples/curl.sh                                   # curl (+ jq if installed)

   pip install apify-client
   python examples/python_example.py                    # Python

   npm install apify-client
   node examples/javascript_example.mjs                 # Node.js 18+
   ```

Example input:

```json
{
    "companies": [
        "https://boards.greenhouse.io/airbnb",
        "https://jobs.lever.co/palantir",
        "ramp"
    ],
    "keywords": ["engineer"],
    "locations": ["New York", "Remote"],
    "remoteOnly": false,
    "onlyNew": true,
    "maxJobsPerCompany": 10,
    "includeDescription": false
}
```

Only `companies` is required. Each entry is a board URL (`boards.greenhouse.io/<name>`, `job-boards.greenhouse.io/<name>`, `jobs.lever.co/<name>`, `jobs.ashbyhq.com/<name>`) or a bare board name. For bare names the actor tries all three ATSs and keeps the board with the most jobs; set `"ats": "greenhouse" | "lever" | "ashby"` to force one.

## What is in here

| Path | What it does |
|---|---|
| [`examples/curl.sh`](examples/curl.sh) | Runs the actor synchronously and prints one line per job |
| [`examples/python_example.py`](examples/python_example.py) | Same with the `apify-client` Python package |
| [`examples/javascript_example.mjs`](examples/javascript_example.mjs) | Same with the `apify-client` npm package |
| [`n8n/workflow.json`](n8n/workflow.json) | n8n workflow: daily schedule, run the actor, keep jobs posted in the last 7 days, post each one to Slack |
| [`INTEGRATION.md`](INTEGRATION.md) | Step-by-step setup for n8n, Make, Zapier/webhooks, Google Sheets and plain cron |

## Good to know

- `onlyNew` memory is kept in a key-value store named `ats-jobs-feed-state` in your account, per saved Apify task and per company. Runs started directly through the API without a task (including these examples) share one memory. Two different scripts calling the actor for the same company will therefore not both see the same new job.
- The first `onlyNew` run returns every current job that matches your filters. Later runs return only new ones.
- Jobs cut off by `maxJobsPerCompany` or by your max cost per run are not remembered, so they come in the next `onlyNew` run.
- Greenhouse's public API has no team, employment type or salary, so those fields are `null` for Greenhouse jobs. Only Greenhouse has `updatedAt`.
- Supported: Greenhouse, Lever and Ashby public boards. Not supported: Workday, SmartRecruiters, Workable, EU-hosted Lever boards (`jobs.eu.lever.co`).
- Price: about $1.50 per 1,000 jobs returned. With `onlyNew` on you pay only for new jobs; filtered-out jobs are not charged.

## Links

- Actor page: https://apify.com/duongtuanvu1111/ats-jobs-feed
- Actor ID for the API: `duongtuanvu1111~ats-jobs-feed`
- Apify API docs: https://docs.apify.com/api/v2
- apify-client for Python: https://docs.apify.com/api/client/python
- apify-client for JavaScript: https://docs.apify.com/api/client/js
