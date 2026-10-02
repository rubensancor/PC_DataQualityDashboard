/* PC_CLINICAL_VAR_DATE_01
   Violations: clinical variable measurement date is in the future.
*/

SELECT
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_CONCEPT_ID,
  m.MEASUREMENT_DATE
FROM @cdmDatabaseSchema.MEASUREMENT m
WHERE m.MEASUREMENT_DATE IS NOT NULL
  AND m.MEASUREMENT_DATE > current_date;
