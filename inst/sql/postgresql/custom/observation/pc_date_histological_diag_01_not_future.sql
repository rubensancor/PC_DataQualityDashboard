/* PC_DATE_HISTO_DIAG_01
   Histological diagnosis date must not be in the future.

   OMOP v1.2.01:
   - OBSERVATION.observation_concept_id = 2000000042
   - Date field: OBSERVATION.observation_date
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION o
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000042
    AND o.OBSERVATION_DATE IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION o
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000042
    AND o.OBSERVATION_DATE IS NOT NULL
    AND o.OBSERVATION_DATE > current_date
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
