/* PC_BIRTHDATE_01
   Birthdate must not be in the future.

   OMOP: PERSON.year_of_birth (mandatory), month_of_birth/day_of_birth may be NULL.
   We build an approximate date using month/day defaulted to 1 when missing.
   PostgreSQL: make_date(year, month, day), current_date.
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
  FROM birthdate_calc
),
viol AS (
  SELECT COUNT(*) AS n
  FROM birthdate_calc
  WHERE birthdate > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
