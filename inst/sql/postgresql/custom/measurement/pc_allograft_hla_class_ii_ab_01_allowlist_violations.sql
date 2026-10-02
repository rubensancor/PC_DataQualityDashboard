/* PC_ALLOGRAFT_HLA_CLASS_II_01
   Violations: HLA Class II measurements outside the allowed set.
*/

SELECT
  m.PERSON_ID,
  m.MEASUREMENT_ID,
  m.MEASUREMENT_CONCEPT_ID,
  m.MEASUREMENT_SOURCE_VALUE
FROM @cdmDatabaseSchema.MEASUREMENT m
WHERE m.MEASUREMENT_SOURCE_VALUE IN (
  'immunological_data.hla_drb1_1',
  'immunological_data.hla_drb1_2',
  'immunological_data.hla_dp_1',
  'immunological_data.hla_dp_2',
  'immunological_data.hla_dqb1_1',
  'immunological_data.hla_dqb1_2'
)
  AND m.MEASUREMENT_CONCEPT_ID NOT IN (
    40760417,
    3013862,
    3038881
  );
