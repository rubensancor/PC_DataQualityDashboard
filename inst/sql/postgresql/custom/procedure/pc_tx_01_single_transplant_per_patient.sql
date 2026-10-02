/* PC_TX_01
   A patient must have at most one transplant procedure
   (clinical trial design constraint)
*/

SELECT
  person_id,
  COUNT(*) AS transplant_count
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
WHERE procedure_concept_id IN (4076862, 4322471)
GROUP BY person_id
HAVING COUNT(*) > 1;
