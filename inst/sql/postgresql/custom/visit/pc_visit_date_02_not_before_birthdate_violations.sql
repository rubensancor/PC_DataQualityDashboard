/* PC_VISIT_DATE_02
   Violations: visit start date is before derived birthdate.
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
  v.PERSON_ID,
  v.VISIT_OCCURRENCE_ID,
  v.VISIT_START_DATE,
  b.birthdate
FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
JOIN birthdate_calc b
  ON b.PERSON_ID = v.PERSON_ID
WHERE v.VISIT_START_DATE IS NOT NULL
  AND v.VISIT_START_DATE < b.birthdate;
