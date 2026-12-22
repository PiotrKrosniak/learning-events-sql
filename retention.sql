-- Measure exact day-7 returns using complete UTC dates, not a rolling weekly window.
BEGIN;
CREATE TEMP TABLE events (id int PRIMARY KEY, learner int, day date);
CREATE TEMP TABLE batch (LIKE events);
INSERT INTO batch VALUES (1,1,'2025-01-01'),(2,1,'2025-01-08'),
 (3,1,'2025-01-08'),(4,2,'2025-01-01'),(5,2,'2025-01-09'),
 (6,3,'2025-01-10'),(7,4,'2025-01-02');
-- Simulate a retried delivery
INSERT INTO events SELECT * FROM batch ON CONFLICT (id) DO NOTHING;
INSERT INTO events SELECT * FROM batch ON CONFLICT (id) DO NOTHING;
CREATE INDEX learner_day ON events(learner,day);
CREATE TEMP VIEW retention AS
WITH cohorts AS (
 SELECT learner, min(day) AS joined FROM events GROUP BY learner
), eligible AS (
 SELECT joined, EXISTS(SELECT FROM events e WHERE e.learner=c.learner
                       AND e.day=c.joined+7) AS returned
 FROM cohorts c WHERE joined+7 <= DATE '2025-01-10'
)
SELECT joined, count(*) AS learners, count(*) FILTER (WHERE returned) AS retained,
 round(avg(returned::int)*100,1) AS pct
FROM eligible GROUP BY joined;
SELECT * FROM retention ORDER BY joined;
DO $$
BEGIN
 IF (SELECT count(*) FROM events) <> 7 OR
    (SELECT array_agg(pct ORDER BY joined) FROM retention)
      IS DISTINCT FROM ARRAY[50.0,0.0] THEN
 RAISE EXCEPTION 'Replay, eligibility or retention regression'; END IF;
END $$;
ROLLBACK;
