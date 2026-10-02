/* PC_DATE_HISTO_DIAG_02
   Violations: histological diagnosis date before derived birthdate.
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
  o.PERSON_ID,
  b.birthdate,
  o.OBSERVATION_DATE,
  o.OBSERVATION_CONCEPT_ID,
  o.OBSERVATION_ID
FROM @cdmDatabaseSchema.OBSERVATION o
JOIN birthdate_calc b
  ON b.PERSON_ID = o.PERSON_ID
WHERE o.OBSERVATION_CONCEPT_ID = 2000000042
  AND o.OBSERVATION_DATE IS NOT NULL
  AND o.OBSERVATION_DATE < b.birthdate;
