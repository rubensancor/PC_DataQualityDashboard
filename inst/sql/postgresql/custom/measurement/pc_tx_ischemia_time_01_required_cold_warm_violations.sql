/* PC_TX_ISCHEMIA_TIME_01_REQUIRED_COLD_WARM
   Rule 14.
   Transplant patients are expected to have cold and warm ischemia time.

   OMOP-new assumptions:
   - Transplant patients are identified by transplant procedure concepts.
   - Cold ischemia time: measurement_concept_id = 3045879.
   - First warm ischemia time: measurement_concept_id = 3043350.
   - OMOP v1.2.01 no longer maps a separate second warm ischemia time.
*/

WITH tx_persons AS (
  SELECT DISTINCT person_id
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
  WHERE procedure_concept_id IN (4076862, 4322471)
),
meas AS (
  SELECT
    person_id,
    SUM(CASE WHEN measurement_concept_id = 3045879 AND value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS cold_rows,
    SUM(CASE WHEN measurement_concept_id = 3043350 AND value_as_number IS NOT NULL THEN 1 ELSE 0 END) AS warm_rows
  FROM @cdmDatabaseSchema.MEASUREMENT
  GROUP BY person_id
)
SELECT
  t.person_id,
  COALESCE(m.cold_rows, 0) AS cold_ischemia_rows,
  COALESCE(m.warm_rows, 0) AS warm_ischemia_rows
FROM tx_persons t
LEFT JOIN meas m
  ON m.person_id = t.person_id
WHERE COALESCE(m.cold_rows, 0) = 0
   OR COALESCE(m.warm_rows, 0) = 0;
