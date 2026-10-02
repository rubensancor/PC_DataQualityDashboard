/* PC_PRA_01
   Violations: last PRA value greater than max PRA value.
*/

SELECT
  mp.PERSON_ID,
  mp.max_pra_value,
  lp.last_pra_value
FROM (
  SELECT
    m.PERSON_ID,
    m.VALUE_AS_NUMBER AS max_pra_value
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.MEASUREMENT_SOURCE_VALUE = 'patient.max_pra'
    AND m.VALUE_AS_NUMBER IS NOT NULL
) mp
JOIN (
  SELECT
    m.PERSON_ID,
    m.VALUE_AS_NUMBER AS last_pra_value
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.MEASUREMENT_SOURCE_VALUE = 'patient.last_pra'
    AND m.VALUE_AS_NUMBER IS NOT NULL
) lp
  ON mp.PERSON_ID = lp.PERSON_ID
WHERE lp.last_pra_value > mp.max_pra_value;
