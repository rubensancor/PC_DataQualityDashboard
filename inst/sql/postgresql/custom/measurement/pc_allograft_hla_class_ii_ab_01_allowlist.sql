/* PC_ALLOGRAFT_HLA_CLASS_II_01
   Allograft HLA Class II typing must be restricted to HLA-DRB1, HLA-DP,
   or HLA-DQB1.

   OMOP v1.2.01 source variables:
   immunological_data.hla_drb1_*, immunological_data.hla_dp_*,
   immunological_data.hla_dqb1_*.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_SOURCE_VALUE IN (
    'immunological_data.hla_drb1_1',
    'immunological_data.hla_drb1_2',
    'immunological_data.hla_dp_1',
    'immunological_data.hla_dp_2',
    'immunological_data.hla_dqb1_1',
    'immunological_data.hla_dqb1_2'
  )
),
viol AS (
  SELECT COUNT(*) AS n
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
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
