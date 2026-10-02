/* PC_ALLOGRAFT_HLA_CLASS_I_01
   Allograft HLA Class I typing must be restricted to HLA-A, HLA-B, or HLA-C.

   OMOP v1.2.01 source variables:
   immunological_data.hla_a_*, immunological_data.hla_b_*,
   immunological_data.hla_c_*.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_SOURCE_VALUE IN (
    'immunological_data.hla_a_1',
    'immunological_data.hla_a_2',
    'immunological_data.hla_b_1',
    'immunological_data.hla_b_2',
    'immunological_data.hla_c_1',
    'immunological_data.hla_c_2'
  )
),
viol AS (
  SELECT COUNT(*) AS n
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
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
