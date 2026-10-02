/* PC_PATIENT_GENDER_01
   Patient sex at birth must be Male or Female only.

   Allowed:
   - 8507 = MALE
   - 8532 = FEMALE
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PERSON p
  WHERE p.GENDER_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PERSON p
  WHERE p.GENDER_CONCEPT_ID IS NOT NULL
    AND p.GENDER_CONCEPT_ID NOT IN (8507, 8532)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
