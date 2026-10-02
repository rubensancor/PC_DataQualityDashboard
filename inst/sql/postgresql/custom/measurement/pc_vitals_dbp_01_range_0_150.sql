/* PC_VITALS_DBP_01
   Diastolic blood pressure (mmHg) must be between 0 and 150 (inclusive).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 3012888 (Diastolic blood pressure)
   - UNIT_CONCEPT_ID = 8876 (millimeter mercury column)
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3012888
    AND m.UNIT_CONCEPT_ID = 8876
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3012888
    AND m.UNIT_CONCEPT_ID = 8876
    AND m.VALUE_AS_NUMBER IS NOT NULL
    AND (m.VALUE_AS_NUMBER < 0 OR m.VALUE_AS_NUMBER > 150)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
