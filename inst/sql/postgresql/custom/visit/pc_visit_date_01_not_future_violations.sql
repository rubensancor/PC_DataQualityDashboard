/* PC_VISIT_DATE_01
   Violations: visit start date is in the future.
*/

SELECT
  v.PERSON_ID,
  v.VISIT_OCCURRENCE_ID,
  v.VISIT_START_DATE
FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
WHERE v.VISIT_START_DATE IS NOT NULL
  AND v.VISIT_START_DATE > current_date;
