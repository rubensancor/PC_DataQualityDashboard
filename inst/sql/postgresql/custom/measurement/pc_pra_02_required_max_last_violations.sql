/* PC_PRA_02_REQUIRED_MAX_LAST
   Rule 69.
   Each PERSON is expected to have max PRA and last PRA.

   OMOP v1.2.01 maps both values to MEASUREMENT.measurement_concept_id
   21493706, distinguished by measurement_source_value.
*/

WITH persons AS (
  SELECT person_id
  FROM @cdmDatabaseSchema.PERSON
),
max_pra AS (
  SELECT
    person_id,
    COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT
  WHERE measurement_concept_id = 21493706
    AND measurement_source_value = 'patient.max_pra'
    AND value_as_number IS NOT NULL
  GROUP BY person_id
),
last_pra AS (
  SELECT
    person_id,
    COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT
  WHERE measurement_concept_id = 21493706
    AND measurement_source_value = 'patient.last_pra'
    AND value_as_number IS NOT NULL
  GROUP BY person_id
)
SELECT
  p.person_id,
  COALESCE(mp.n, 0) AS max_pra_rows,
  COALESCE(lp.n, 0) AS last_pra_rows
FROM persons p
LEFT JOIN max_pra mp
  ON mp.person_id = p.person_id
LEFT JOIN last_pra lp
  ON lp.person_id = p.person_id
WHERE COALESCE(mp.n, 0) = 0
   OR COALESCE(lp.n, 0) = 0;
