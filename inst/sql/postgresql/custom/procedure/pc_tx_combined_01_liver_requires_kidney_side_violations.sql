/* PC_TX_COMBINED_01
   List of COMBINED patients with liver transplant
   but missing kidney transplant.
*/

SELECT DISTINCT l.person_id
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE l
WHERE l.procedure_concept_id = 4076862
  AND NOT EXISTS (
    SELECT 1
    FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE k
    WHERE k.person_id = l.person_id
      AND k.procedure_concept_id = 4322471
  );
