/* PC_CLINICAL_VAR_DATE_03
   Violations: clinical variable measurement date is before the first visit date.
*/

WITH visit_min AS (
  SELECT
    v.PERSON_ID,
    MIN(v.VISIT_START_DATE) AS first_visit_date
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_START_DATE IS NOT NULL
  GROUP BY v.PERSON_ID
)
SELECT
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_CONCEPT_ID,
  m.MEASUREMENT_DATE,
  v.first_visit_date
FROM @cdmDatabaseSchema.MEASUREMENT m
JOIN visit_min v
  ON v.PERSON_ID = m.PERSON_ID
WHERE m.MEASUREMENT_DATE IS NOT NULL
  AND m.MEASUREMENT_DATE < v.first_visit_date;
