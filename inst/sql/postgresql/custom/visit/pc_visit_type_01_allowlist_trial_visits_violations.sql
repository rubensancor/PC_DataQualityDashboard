/* PC_VISIT_TYPE_01
   Violations: visits not mapped to the outpatient visit concept or without an
   allowed trial visit type observation.
*/

SELECT
  v.PERSON_ID,
  v.VISIT_START_DATE,
  v.VISIT_END_DATE,
  v.VISIT_CONCEPT_ID,
  v.VISIT_OCCURRENCE_ID,
  vt.OBSERVATION_CONCEPT_ID AS visit_type_observation_concept_id
FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
LEFT JOIN @cdmDatabaseSchema.OBSERVATION vt
  ON vt.VISIT_OCCURRENCE_ID = v.VISIT_OCCURRENCE_ID
 AND vt.OBSERVATION_CONCEPT_ID IN (
   2000000002, 4081745, 44789369, 4103967,
   4081746, 44789049, 2000000003, 2000000004
 )
WHERE v.VISIT_CONCEPT_ID IS NOT NULL
  AND (
    v.VISIT_CONCEPT_ID <> 9202
    OR vt.OBSERVATION_ID IS NULL
  );
