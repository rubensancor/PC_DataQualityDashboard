/* PC_TX_TYPE_01
   Violations: persons whose transplant procedure pattern does not match Liver/Kidney/Combined.
*/

WITH tx_counts AS (
  SELECT
    p.PERSON_ID,
    SUM(CASE WHEN p.PROCEDURE_CONCEPT_ID = 4076862 THEN 1 ELSE 0 END) AS liver_tx_count,
    SUM(CASE WHEN p.PROCEDURE_CONCEPT_ID = 4322471 THEN 1 ELSE 0 END) AS kidney_tx_count
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
  GROUP BY p.PERSON_ID
)
SELECT
  PERSON_ID,
  liver_tx_count,
  kidney_tx_count
FROM tx_counts
WHERE NOT (
    (liver_tx_count = 1 AND kidney_tx_count = 0) OR
    (liver_tx_count = 0 AND kidney_tx_count >= 1) OR
    (liver_tx_count = 1 AND kidney_tx_count >= 1)
  )
  OR liver_tx_count > 1;
