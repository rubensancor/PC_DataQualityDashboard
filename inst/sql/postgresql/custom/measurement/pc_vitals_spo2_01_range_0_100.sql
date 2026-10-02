/* PC_VITALS_SPO2_01
   Oxygen saturation at rest must be between 0 and 100 (inclusive).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 4196147 (Peripheral oxygen saturation)
   Note: unit not filtered (add UNIT_CONCEPT_ID filter if standardized in ETL).
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 4196147
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 4196147
    AND m.VALUE_AS_NUMBER IS NOT NULL
    AND (m.VALUE_AS_NUMBER < 0 OR m.VALUE_AS_NUMBER > 100)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
