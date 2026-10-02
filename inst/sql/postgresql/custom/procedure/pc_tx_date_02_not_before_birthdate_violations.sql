/* PC_TRANSPLANT_DATE_02
   Violations: transplant procedure date is before derived birthdate.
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
)
SELECT
  pr.PERSON_ID,
  pr.PROCEDURE_OCCURRENCE_ID,
  pr.PROCEDURE_CONCEPT_ID,
  pr.PROCEDURE_DATE,
  b.birthdate
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
JOIN birthdate_calc b
  ON b.PERSON_ID = pr.PERSON_ID
WHERE pr.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
  AND pr.PROCEDURE_DATE IS NOT NULL
  AND pr.PROCEDURE_DATE < b.birthdate;
