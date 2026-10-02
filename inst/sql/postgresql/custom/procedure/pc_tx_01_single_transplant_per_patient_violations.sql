/* PC_TX_01
Violations: a patient has more than one transplant procedure.
*/
  
  SELECT
p.PERSON_ID,
p.PROCEDURE_OCCURRENCE_ID,
p.PROCEDURE_CONCEPT_ID,
p.PROCEDURE_DATE
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
WHERE p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
AND p.PERSON_ID IN (
  SELECT person_id
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
  WHERE procedure_concept_id IN (4076862, 4322471)
  GROUP BY person_id
  HAVING COUNT(*) > 1
);
