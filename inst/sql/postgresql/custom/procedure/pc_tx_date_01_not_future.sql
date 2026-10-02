/* PC_TRANSPLANT_DATE_01
   Transplant date (procedure_date) must not be in the future.

   Transplant procedures are identified using:
   - Liver transplant: 4076862
   - Kidney transplant: 4322471
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
    AND p.PROCEDURE_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
    AND p.PROCEDURE_DATE IS NOT NULL
    AND p.PROCEDURE_DATE > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
