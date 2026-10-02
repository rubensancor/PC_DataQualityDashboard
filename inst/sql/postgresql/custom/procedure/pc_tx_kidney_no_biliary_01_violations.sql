/* PC_TX_KIDNEY_NO_BILIARY_01
   Violations: kidney transplant patients with biliary anastomosis recorded.
*/

WITH kidney_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4322471
)
SELECT
  pr.PERSON_ID,
  pr.PROCEDURE_OCCURRENCE_ID,
  pr.PROCEDURE_DATE,
  pr.PROCEDURE_CONCEPT_ID,
  pr.PROCEDURE_SOURCE_VALUE
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
JOIN kidney_tx k
  ON k.PERSON_ID = pr.PERSON_ID
WHERE pr.PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis';
