/* PC_BIRTHDATE_01
   Violations: computed birthdate (using month/day defaults) is in the future.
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
  PERSON_ID,
  birthdate
FROM birthdate_calc
WHERE birthdate > current_date;
