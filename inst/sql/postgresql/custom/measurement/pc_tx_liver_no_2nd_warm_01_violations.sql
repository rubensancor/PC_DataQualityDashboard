/* PC_TX_LIVER_NO_2ND_WARM_01
   Violations: liver transplant patients with a 2_warm_ischemia_time measurement recorded.
*/

WITH liver_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4076862
)
SELECT
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_DATE,
  m.VALUE_AS_NUMBER,
  m.MEASUREMENT_SOURCE_VALUE
FROM @cdmDatabaseSchema.MEASUREMENT m
JOIN liver_tx l
  ON l.PERSON_ID = m.PERSON_ID
WHERE m.MEASUREMENT_SOURCE_VALUE = 'transplant.2_warm_ischemia_time';
