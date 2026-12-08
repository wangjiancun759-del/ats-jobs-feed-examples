// Run ATS Jobs Feed (Greenhouse, Lever & Ashby) and print the jobs it returns.
//
// npm install apify-client
// APIFY_TOKEN=... node javascript_example.mjs
import { ApifyClient } from 'apify-client';

const client = new ApifyClient({ token: process.env.APIFY_TOKEN });

const input = {
    companies: [
        'https://boards.greenhouse.io/airbnb',
        'https://jobs.lever.co/palantir',
        'ramp', // bare name: the actor checks all three ATSs and keeps the biggest board
    ],
    keywords: ['engineer'],
    locations: ['New York', 'Remote'],
    maxJobsPerCompany: 5,
    includeDescription: false,
    onlyNew: false, // true: return only jobs not returned by earlier runs (direct API runs share one memory)
};

// Starts the run and waits for it to finish.
const run = await client.actor('duongtuanvu1111/ats-jobs-feed').call(input);
const { items } = await client.dataset(run.defaultDatasetId).listItems();

for (const job of items) {
    const remote = job.remote ? ' [remote]' : '';
    const pay = job.compensation ? ` | ${job.compensation}` : ''; // null for Greenhouse
    console.log(`${job.company} (${job.ats}): ${job.title} - ${job.location}${remote}${pay}`);
    console.log(`    posted ${job.postedAt}  ${job.url}`);
}
