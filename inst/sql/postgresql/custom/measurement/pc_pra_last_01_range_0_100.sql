/* PC_PRA_LAST_01: last_pra must be between 0 and 100 (inclusive) */

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.UNIT_CONCEPT_ID = 8554
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.UNIT_CONCEPT_ID = 8554
    AND m.VALUE_AS_NUMBER IS NOT NULL
    AND (m.VALUE_AS_NUMBER < 0 OR m.VALUE_AS_NUMBER > 100)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
