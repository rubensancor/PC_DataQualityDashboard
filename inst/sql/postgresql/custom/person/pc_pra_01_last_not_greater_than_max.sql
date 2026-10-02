/* PC_PRA_01
   Last PRA value must not be greater than Max PRA value.

   OMOP v1.2.01 maps both values to measurement_concept_id = 21493706,
   so the CRF source value is used to distinguish patient.max_pra from
   patient.last_pra.
*/

WITH max_pra AS (
  SELECT
    m.PERSON_ID,
    m.VALUE_AS_NUMBER AS max_pra_value
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.MEASUREMENT_SOURCE_VALUE = 'patient.max_pra'
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
last_pra AS (
  SELECT
    m.PERSON_ID,
    m.VALUE_AS_NUMBER AS last_pra_value
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 21493706
    AND m.MEASUREMENT_SOURCE_VALUE = 'patient.last_pra'
    AND m.VALUE_AS_NUMBER IS NOT NULL
),
denom AS (
  SELECT COUNT(*) AS n
  FROM max_pra mp
  JOIN last_pra lp
    ON mp.PERSON_ID = lp.PERSON_ID
),
viol AS (
  SELECT COUNT(*) AS n
  FROM max_pra mp
  JOIN last_pra lp
    ON mp.PERSON_ID = lp.PERSON_ID
  WHERE lp.last_pra_value > mp.max_pra_value
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
