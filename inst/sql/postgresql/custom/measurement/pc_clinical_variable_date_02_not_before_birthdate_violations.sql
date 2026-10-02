/* PC_CLINICAL_VAR_DATE_02
   Violations: clinical variable measurement date is before derived birthdate.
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
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_CONCEPT_ID,
  m.MEASUREMENT_DATE,
  b.birthdate
FROM @cdmDatabaseSchema.MEASUREMENT m
JOIN birthdate_calc b
  ON b.PERSON_ID = m.PERSON_ID
WHERE m.MEASUREMENT_DATE IS NOT NULL
  AND m.MEASUREMENT_DATE < b.birthdate;
