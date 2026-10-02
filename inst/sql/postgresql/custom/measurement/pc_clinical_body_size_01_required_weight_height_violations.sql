/* PC_CLINICAL_BODY_SIZE_01_REQUIRED_WEIGHT_HEIGHT
   Rule 36.
   Each visit is expected to have weight and height measurements.

   OMOP-new assumptions:
   - Weight = measurement_concept_id 3025315, unit kg (9529).
   - Height = measurement_concept_id 3036277, unit cm (8582).
   - BMI is not mapped in the current OMOP workbook, so this check covers the
     implementable weight/height part of the rule.
   - Measurements are matched to visits by person_id and visit_start_date.
*/

WITH visit_days AS (
  SELECT
    visit_occurrence_id,
    person_id,
    visit_start_date
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE
  WHERE visit_start_date IS NOT NULL
),
body_size_counts AS (
  SELECT
    v.visit_occurrence_id,
    SUM(CASE WHEN m.measurement_concept_id = 3025315 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS weight_rows,
    SUM(CASE WHEN m.measurement_concept_id = 3036277 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS height_rows
  FROM visit_days v
  LEFT JOIN @cdmDatabaseSchema.MEASUREMENT m
    ON m.person_id = v.person_id
   AND m.measurement_date = v.visit_start_date
   AND m.measurement_concept_id IN (3025315, 3036277)
  GROUP BY v.visit_occurrence_id
)
SELECT
  v.visit_occurrence_id,
  v.person_id,
  v.visit_start_date,
  COALESCE(c.weight_rows, 0) AS weight_rows,
  COALESCE(c.height_rows, 0) AS height_rows
FROM visit_days v
LEFT JOIN body_size_counts c
  ON c.visit_occurrence_id = v.visit_occurrence_id
WHERE COALESCE(c.weight_rows, 0) = 0
   OR COALESCE(c.height_rows, 0) = 0;
