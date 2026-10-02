/* PC_TRANSPLANT_DATE_02
   Transplant date (procedure_date) must not be before birthdate.

   Birthdate is derived from PERSON year/month/day,
   defaulting month/day to 1 when missing.
*/

WITH birthdate_calc AS (
  SELECT
    p.PERSON_ID,
    make_date(
      p.YEAR_OF_BIRTH,
      COALESCE(p.MONTH_OF_BIRTH, 1),
      COALESCE(p.DAY_OF_BIRTH, 1)
    ) AS birthdate
  FROM @cdmDatabaseSchema.PERSON p
  WHERE p.YEAR_OF_BIRTH IS NOT NULL
),
denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
  JOIN birthdate_calc b
    ON b.PERSON_ID = pr.PERSON_ID
  WHERE pr.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
    AND pr.PROCEDURE_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
  JOIN birthdate_calc b
    ON b.PERSON_ID = pr.PERSON_ID
  WHERE pr.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
    AND pr.PROCEDURE_DATE IS NOT NULL
    AND pr.PROCEDURE_DATE < b.birthdate
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
