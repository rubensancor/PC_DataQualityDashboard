/* PC_VITALS_TEMP_01
   Body temperature must be between 34 and 45 (inclusive).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 3020891 (Body temperature)
   Note: unit not filtered (add UNIT_CONCEPT_ID if standardized, e.g., Celsius).
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3020891
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3020891
    AND m.VALUE_AS_NUMBER IS NOT NULL
    AND (m.VALUE_AS_NUMBER < 34 OR m.VALUE_AS_NUMBER > 45)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
