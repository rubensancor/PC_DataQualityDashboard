/* PC_CLINICAL_VAR_DATE_03
   Clinical variable measurement date must not be before the visit start date.

   The earliest visit_start_date per person is used as reference,
   as MEASUREMENT records are not explicitly linked to VISIT_OCCURRENCE.
*/

WITH visit_min AS (
  SELECT
    v.PERSON_ID,
    MIN(v.VISIT_START_DATE) AS first_visit_date
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_START_DATE IS NOT NULL
  GROUP BY v.PERSON_ID
),
denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  JOIN visit_min v
    ON v.PERSON_ID = m.PERSON_ID
  WHERE m.MEASUREMENT_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  JOIN visit_min v
    ON v.PERSON_ID = m.PERSON_ID
  WHERE m.MEASUREMENT_DATE IS NOT NULL
    AND m.MEASUREMENT_DATE < v.first_visit_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
