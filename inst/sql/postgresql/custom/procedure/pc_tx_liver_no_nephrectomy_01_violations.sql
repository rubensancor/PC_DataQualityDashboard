/* PC_TX_LIVER_NO_NEPHRECTOMY_01
   Violations: liver transplant patients with nephrectomy_original_kidney recorded.
*/

WITH liver_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4076862
)
SELECT
  pr.PERSON_ID,
  pr.PROCEDURE_OCCURRENCE_ID,
  pr.PROCEDURE_DATE,
  pr.PROCEDURE_CONCEPT_ID,
  pr.PROCEDURE_SOURCE_VALUE
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
JOIN liver_tx l
  ON l.PERSON_ID = pr.PERSON_ID
WHERE pr.PROCEDURE_SOURCE_VALUE = 'patient.nephrectomy_original_kidney';
