/* PC_VITALS_BP_01_DBP_NOT_GREATER_SBP
   Rule 45.
   Diastolic blood pressure must not be greater than systolic blood pressure.

   OMOP-new assumptions:
   - SBP: measurement_concept_id = 3004249.
   - DBP: measurement_concept_id = 3012888.
   - Measurements are paired by person_id and measurement_date because the old
     mapping does not reliably link measurements to a visit_occurrence_id.
*/

WITH sbp AS (
  SELECT
    person_id,
    measurement_date,
    MAX(value_as_number) AS sbp_value
  FROM @cdmDatabaseSchema.MEASUREMENT
  WHERE measurement_concept_id = 3004249
    AND value_as_number IS NOT NULL
    AND measurement_date IS NOT NULL
  GROUP BY person_id, measurement_date
),
dbp AS (
  SELECT
    person_id,
    measurement_date,
    MAX(value_as_number) AS dbp_value
  FROM @cdmDatabaseSchema.MEASUREMENT
  WHERE measurement_concept_id = 3012888
    AND value_as_number IS NOT NULL
    AND measurement_date IS NOT NULL
  GROUP BY person_id, measurement_date
)
SELECT
  d.person_id,
  d.measurement_date,
  s.sbp_value,
  d.dbp_value
FROM dbp d
JOIN sbp s
  ON s.person_id = d.person_id
 AND s.measurement_date = d.measurement_date
WHERE d.dbp_value > s.sbp_value;
