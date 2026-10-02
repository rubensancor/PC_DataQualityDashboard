/* PC_PRIMARY_DIAG_DATE_02
   Primary diagnosis date must not be before birthdate.

   Identified as:
   - CONDITION_STATUS_CONCEPT_ID = 32902 (Primary diagnosis)

   Birthdate is derived from PERSON year/month/day (month/day default to 1 if missing).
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
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  JOIN birthdate_calc b
    ON b.PERSON_ID = c.PERSON_ID
  WHERE c.CONDITION_STATUS_CONCEPT_ID = 32902
    AND c.CONDITION_START_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  JOIN birthdate_calc b
    ON b.PERSON_ID = c.PERSON_ID
  WHERE c.CONDITION_STATUS_CONCEPT_ID = 32902
    AND c.CONDITION_START_DATE IS NOT NULL
    AND c.CONDITION_START_DATE < b.birthdate
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
