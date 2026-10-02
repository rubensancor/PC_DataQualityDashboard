/* PC_CLINICAL_VAR_DATE_01
   Clinical variable measurement date must not be in the future.
   Uses MEASUREMENT.MEASUREMENT_DATE.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_DATE IS NOT NULL
    AND m.MEASUREMENT_DATE > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
