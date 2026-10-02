/* PC_TX_SURGICAL_INFO_01_REQUIRED_WEIGHT_RATIO_VESSEL_MISMATCH
   Rule 13.
   Transplant patients are expected to have D/R weight ratio and vessel mismatch.

   OMOP-new assumptions:
   - D/R weight ratio: MEASUREMENT.measurement_concept_id = 2000000009.
   - Vessel mismatch D/R: OBSERVATION.observation_concept_id = 2000000010.
*/

WITH tx_persons AS (
  SELECT DISTINCT person_id
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
  WHERE procedure_concept_id IN (4076862, 4322471)
),
ratio_rows AS (
  SELECT
    person_id,
    COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT
  WHERE measurement_concept_id = 2000000009
    AND value_as_number IS NOT NULL
  GROUP BY person_id
),
vessel_rows AS (
  SELECT
    person_id,
    COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION
  WHERE observation_concept_id = 2000000010
  GROUP BY person_id
)
SELECT
  t.person_id,
  COALESCE(r.n, 0) AS dr_weight_ratio_rows,
  COALESCE(v.n, 0) AS vessel_mismatch_rows
FROM tx_persons t
LEFT JOIN ratio_rows r
  ON r.person_id = t.person_id
LEFT JOIN vessel_rows v
  ON v.person_id = t.person_id
WHERE COALESCE(r.n, 0) = 0
   OR COALESCE(v.n, 0) = 0;
