/* PC_PATIENT_GENDER_01
   Violations: patients with gender_concept_id not in {Male, Female}.
*/

SELECT
  p.PERSON_ID,
  p.GENDER_CONCEPT_ID,
  p.YEAR_OF_BIRTH,
  p.MONTH_OF_BIRTH,
  p.DAY_OF_BIRTH
FROM @cdmDatabaseSchema.PERSON p
WHERE p.GENDER_CONCEPT_ID IS NOT NULL
  AND p.GENDER_CONCEPT_ID NOT IN (8507, 8532);
