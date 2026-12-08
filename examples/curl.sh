#!/usr/bin/env bash
# Run ATS Jobs Feed (Greenhouse, Lever & Ashby) and print one line per job.
# Usage: APIFY_TOKEN=... ./curl.sh
# Needs: curl. jq is optional (used only to format the output).
set -euo pipefail
: "${APIFY_TOKEN:?Set APIFY_TOKEN (Apify Console > Settings > API & Integrations)}"

ACTOR="duongtuanvu1111~ats-jobs-feed"

# Starts a run, waits for it to finish (up to 300 s) and returns the dataset items as JSON.
# onlyNew: true would return only jobs not returned before (direct API runs share one memory).
curl -sS --fail-with-body -X POST \
  "https://api.apify.com/v2/acts/${ACTOR}/run-sync-get-dataset-items" \
  -H "Authorization: Bearer ${APIFY_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
        "companies": ["https://boards.greenhouse.io/airbnb", "https://jobs.lever.co/palantir", "ramp"],
        "keywords": ["engineer"],
        "maxJobsPerCompany": 5,
        "includeDescription": false,
        "onlyNew": false
      }' \
  | if command -v jq >/dev/null; then
      jq -r '.[] | "\(.ats)\t\(.company)\t\(.title)\t\(.location)\tremote=\(.remote)\t\(.compensation // "-")\t\(.url)"'
    else
      cat
    fi
