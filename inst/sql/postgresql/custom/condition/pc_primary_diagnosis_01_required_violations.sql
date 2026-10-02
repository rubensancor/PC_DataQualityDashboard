/* PC_PRIMARY_DIAGNOSIS_01_REQUIRED
   Rule 10.
   Each PERSON is expected to have a primary diagnosis condition and date.

   OMOP-new assumptions:
   - Primary diagnosis is represented using condition_status_concept_id = 32902.
   - Diagnosis value is condition_concept_id.
   - Diagnosis date is condition_start_date.
*/

WITH persons AS (
  SELECT person_id
  FROM @cdmDatabaseSchema.PERSON
),
primary_dx AS (
  SELECT
    person_id,
    COUNT(*) AS dx_rows,
    SUM(CASE WHEN condition_concept_id IS NOT NULL AND condition_concept_id <> 0 THEN 1 ELSE 0 END) AS dx_concept_rows,
    SUM(CASE WHEN condition_start_date IS NOT NULL THEN 1 ELSE 0 END) AS dx_date_rows
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE
  WHERE condition_status_concept_id = 32902
  GROUP BY person_id
)
SELECT
  p.person_id,
  COALESCE(d.dx_rows, 0) AS primary_diagnosis_rows,
  COALESCE(d.dx_concept_rows, 0) AS diagnosis_value_rows,
  COALESCE(d.dx_date_rows, 0) AS diagnosis_date_rows
FROM persons p
LEFT JOIN primary_dx d
  ON d.person_id = p.person_id
WHERE COALESCE(d.dx_concept_rows, 0) = 0
   OR COALESCE(d.dx_date_rows, 0) = 0;
