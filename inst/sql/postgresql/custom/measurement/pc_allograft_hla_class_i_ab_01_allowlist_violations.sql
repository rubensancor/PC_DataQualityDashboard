/* PC_ALLOGRAFT_HLA_CLASS_I_01
   Violations: HLA Class I measurements outside the allowed set.
*/

SELECT
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_CONCEPT_ID,
  m.MEASUREMENT_SOURCE_VALUE
FROM @cdmDatabaseSchema.MEASUREMENT m
WHERE m.MEASUREMENT_SOURCE_VALUE IN (
  'immunological_data.hla_a_1',
  'immunological_data.hla_a_2',
  'immunological_data.hla_b_1',
  'immunological_data.hla_b_2',
  'immunological_data.hla_c_1',
  'immunological_data.hla_c_2'
)
  AND m.MEASUREMENT_CONCEPT_ID NOT IN (
    3024471,
    3025311,
    3026777
  );
