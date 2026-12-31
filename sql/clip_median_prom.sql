WITH raw AS (
  SELECT ts, payload_bytes, LAG(payload_bytes) OVER (ORDER BY ts) AS prev_bytes
  FROM read_csv_auto('clipboard.log.gz')
),
dedup AS (
  SELECT ts, payload_bytes FROM raw WHERE payload_bytes IS DISTINCT FROM prev_bytes
)
SELECT format('clip_median_bytes {}',
  median(payload_bytes) OVER (ORDER BY ts ROWS BETWEEN 4 PRECEDING AND CURRENT ROW)
) AS metric
FROM dedup;