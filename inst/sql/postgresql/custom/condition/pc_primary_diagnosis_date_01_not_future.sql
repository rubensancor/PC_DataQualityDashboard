/* PC_PRIMARY_DIAG_DATE_01
   Primary diagnosis date must not be in the future.

   Identified as:
   - CONDITION_OCCURRENCE.CONDITION_STATUS_CONCEPT_ID = 32902 (Primary diagnosis)
   - Date field: CONDITION_START_DATE
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_STATUS_CONCEPT_ID = 32902
    AND c.CONDITION_START_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_STATUS_CONCEPT_ID = 32902
    AND c.CONDITION_START_DATE IS NOT NULL
    AND c.CONDITION_START_DATE > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
