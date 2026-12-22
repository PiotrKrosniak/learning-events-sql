# Day-seven learner retention

Replay event batches without double-counting learners and keep immature cohorts out of retention metrics.

## Run the checks

PostgreSQL 14+ with temporary table permissions. Run in a fresh session.

```sh
psql -X -v ON_ERROR_STOP=1 -d postgres -f retention.sql
```

## How to interpret the result

The SQL fixture includes a retried batch, two events on the same return day, a day-eight return and one learner without a full observation window. The script expects 50% retention for the first cohort and 0% for the second. It rolls back after the assertions.

Use immutable event IDs for this pattern. If corrections reuse IDs, replace the conflict rule with a version-aware update. The observation cutoff is explicit so a delayed feed cannot silently change the denominator.

---

Standalone portfolio example using synthetic inputs. No institutional datasets or deployment credentials are required.
