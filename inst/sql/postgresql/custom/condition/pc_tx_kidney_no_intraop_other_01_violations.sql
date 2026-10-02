/* PC_TX_KIDNEY_NO_INTRAOP_OTHER_01
   Violations: kidney transplant patients with intraoperative_complications_other recorded.
*/

WITH kidney_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4322471
)
SELECT
  c.PERSON_ID,
  c.CONDITION_OCCURRENCE_ID,
  c.CONDITION_START_DATE,
  c.CONDITION_CONCEPT_ID,
  c.CONDITION_SOURCE_VALUE
FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
JOIN kidney_tx k
  ON k.PERSON_ID = c.PERSON_ID
WHERE c.CONDITION_SOURCE_VALUE = 'transplant.intraoperative_complications_other';
