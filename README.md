# keepalive

A GitHub Actions cron that pings my free-tier apps so they are awake when people visit.

## What gets pinged

| File | Apps | When |
|---|---|---|
| `render-urls.txt` | relay, kashit, tandem, cacheopt-api, hostel-splitwise-api | Twice an hour, 09:30 AM to 4:00 PM IST |
| `other-urls.txt` | customer360 (Streamlit) | Same as above, plus 9:30 PM and 3:30 AM IST |

## Why Render is only pinged for part of the day

Render's free plan gives each account **750 instance hours a month**, and a service
counts hours whenever it is awake. Keeping these 5 services awake all day would need
about 5 × 24 × 31 = 3,720 hours. If the account runs out, Render suspends every free
service until the next month.

A ping wakes a service and it stays up for about 15 minutes, then sleeps until the next ping.

- 14 pings a day × about 16 minutes awake = about 3.7 hours a day per service
- 3.7 hours × 5 services × 31 days = **about 580 hours a month**
- That leaves about 170 hours for real visitors outside the window

## Changing it

- **Move the window:** edit the first `cron:` line in `.github/workflows/keepalive.yml` (times are UTC).
- **Add or remove an app:** edit `render-urls.txt` or `other-urls.txt`.
  For every Render service you add, shrink the window so the total stays under 750:
  `pings per day × 16 min × services × 31 / 60` must stay well below 750.
- **Run it now:** Actions tab → Keep alive → Run workflow.

GitHub can start scheduled runs 5 to 20 minutes late when it is busy. That only lowers hour use.
If an app fails to respond, the run fails and GitHub emails you.
