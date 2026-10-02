/* PC_VITALS_HR_01
   Heart rate must be between 0 and 300 (inclusive).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 3027018 (Heart rate)
   Note: unit not filtered (add UNIT_CONCEPT_ID filter if standardized in ETL).
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3027018
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3027018
    AND m.VALUE_AS_NUMBER IS NOT NULL
    AND (m.VALUE_AS_NUMBER < 0 OR m.VALUE_AS_NUMBER > 300)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
