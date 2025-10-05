-- db/init.sql
CREATE TABLE IF NOT EXISTS events (
  id BIGSERIAL PRIMARY KEY,
  event_id TEXT UNIQUE,
  event_time TIMESTAMPTZ NOT NULL,
  event_type TEXT NOT NULL,
  payload_json JSONB NOT NULL
);

-- Helpful time bucket view for Grafana (events/minute by type)
CREATE OR REPLACE VIEW v_event_counts AS
SELECT
  date_trunc('minute', event_time) AS ts_min,
  event_type,
  count(*) AS cnt
FROM events
GROUP BY 1,2
ORDER BY 1,2;