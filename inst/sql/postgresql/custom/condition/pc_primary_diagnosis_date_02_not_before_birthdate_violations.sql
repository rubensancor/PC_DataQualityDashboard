/* PC_PRIMARY_DIAG_DATE_02
   Violations: primary diagnosis date before derived birthdate.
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
  c.PERSON_ID,
  b.birthdate,
  c.CONDITION_START_DATE,
  c.CONDITION_CONCEPT_ID,
  c.CONDITION_OCCURRENCE_ID
FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
JOIN birthdate_calc b
  ON b.PERSON_ID = c.PERSON_ID
WHERE c.CONDITION_STATUS_CONCEPT_ID = 32902
  AND c.CONDITION_START_DATE IS NOT NULL
  AND c.CONDITION_START_DATE < b.birthdate;
