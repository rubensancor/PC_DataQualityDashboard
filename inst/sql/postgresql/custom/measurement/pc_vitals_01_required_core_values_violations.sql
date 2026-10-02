/* PC_VITALS_01_REQUIRED_CORE_VALUES
   Rules 44 and 46.
   Each visit is expected to have core vital sign measurements.

   OMOP-new assumptions:
   - Measurements are matched to visits by person_id and visit_start_date because
     the old mapping may not populate visit_occurrence_id consistently.
   - SBP = 3004249, DBP = 3012888, heart rate = 3027018,
     SpO2 = 4196147, temperature = 3020891.
*/

WITH visit_days AS (
  SELECT
    visit_occurrence_id,
    person_id,
    visit_start_date
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE
  WHERE visit_start_date IS NOT NULL
),
vital_counts AS (
  SELECT
    v.visit_occurrence_id,
    SUM(CASE WHEN m.measurement_concept_id = 3004249 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS sbp_rows,
    SUM(CASE WHEN m.measurement_concept_id = 3012888 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS dbp_rows,
    SUM(CASE WHEN m.measurement_concept_id = 3027018 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS hr_rows,
    SUM(CASE WHEN m.measurement_concept_id = 4196147 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS spo2_rows,
    SUM(CASE WHEN m.measurement_concept_id = 3020891 AND m.value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS temp_rows
  FROM visit_days v
  LEFT JOIN @cdmDatabaseSchema.MEASUREMENT m
    ON m.person_id = v.person_id
   AND m.measurement_date = v.visit_start_date
   AND m.measurement_concept_id IN (3004249, 3012888, 3027018, 4196147, 3020891)
  GROUP BY v.visit_occurrence_id
)
SELECT
  v.visit_occurrence_id,
  v.person_id,
  v.visit_start_date,
  COALESCE(c.sbp_rows, 0) AS sbp_rows,
  COALESCE(c.dbp_rows, 0) AS dbp_rows,
  COALESCE(c.hr_rows, 0) AS heart_rate_rows,
  COALESCE(c.spo2_rows, 0) AS spo2_rows,
  COALESCE(c.temp_rows, 0) AS temperature_rows
FROM visit_days v
LEFT JOIN vital_counts c
  ON c.visit_occurrence_id = v.visit_occurrence_id
WHERE COALESCE(c.sbp_rows, 0) = 0
   OR COALESCE(c.dbp_rows, 0) = 0
   OR COALESCE(c.hr_rows, 0) = 0
   OR COALESCE(c.spo2_rows, 0) = 0
   OR COALESCE(c.temp_rows, 0) = 0;
