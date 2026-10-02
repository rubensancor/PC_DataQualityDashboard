/* PC_VISIT_DATE_01
   Visit start date must not be in the future.
   Uses VISIT_OCCURRENCE.VISIT_START_DATE.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_START_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_START_DATE IS NOT NULL
    AND v.VISIT_START_DATE > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
