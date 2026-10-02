/* PC_TX_INTRAOP_COMPLICATIONS_01
   Violations: intraoperative complication condition concepts outside the allowed set.
*/

SELECT
  c.PERSON_ID,
  c.CONDITION_OCCURRENCE_ID,
  c.CONDITION_CONCEPT_ID,
  c.CONDITION_START_DATE,
  c.CONDITION_SOURCE_VALUE
FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
WHERE c.CONDITION_SOURCE_VALUE IN (
  'transplant.intraoperative_complications',
  'transplant.intraoperative_complications_other'
)
  AND c.CONDITION_CONCEPT_ID IS NOT NULL
  AND c.CONDITION_CONCEPT_ID NOT IN (
    4308716,
    4132549,
    4308537,
    2000000031,
    42538061
  );
