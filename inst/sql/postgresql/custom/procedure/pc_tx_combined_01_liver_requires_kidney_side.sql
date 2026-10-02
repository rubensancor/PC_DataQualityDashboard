/* PC_TX_COMBINED_01
   Combined transplant consistency check.

   For patients classified as COMBINED:
   - Liver transplant (4076862) must be accompanied by
     a kidney transplant procedure (4322471).

   Assumption:
   - Input population is already restricted to COMBINED patients.
*/

WITH liver_patients AS (
  SELECT DISTINCT person_id
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
  WHERE procedure_concept_id = 4076862
),
viol AS (
  SELECT lp.person_id
  FROM liver_patients lp
  WHERE NOT EXISTS (
    SELECT 1
    FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE k
    WHERE k.person_id = lp.person_id
      AND k.procedure_concept_id = 4322471
  )
)
SELECT
  (SELECT COUNT(*) FROM viol) AS num_violated_rows,
  (SELECT COUNT(*) FROM liver_patients) AS num_denominator_rows,
  1.0 * (SELECT COUNT(*) FROM viol)
    / NULLIF((SELECT COUNT(*) FROM liver_patients), 0) AS pct_violated_rows;
