/* PC_DATE_HISTO_DIAG_02
   Histological diagnosis date must not be before birthdate.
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
  FROM @cdmDatabaseSchema.OBSERVATION o
  JOIN birthdate_calc b
    ON b.PERSON_ID = o.PERSON_ID
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000042
    AND o.OBSERVATION_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION o
  JOIN birthdate_calc b
    ON b.PERSON_ID = o.PERSON_ID
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000042
    AND o.OBSERVATION_DATE IS NOT NULL
    AND o.OBSERVATION_DATE < b.birthdate
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
