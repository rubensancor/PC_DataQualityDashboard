/* PC_TX_LIVER_NO_2ND_WARM_01
   If transplant type is Liver, 2_warm_ischemia_time must not be recorded.

   Liver transplant type identified by:
   - PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
   - PROCEDURE_CONCEPT_ID = 4076862
   Forbidden variable identified by:
   - MEASUREMENT_SOURCE_VALUE = 'transplant.2_warm_ischemia_time'
*/

WITH liver_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4076862
),
denom AS (
  SELECT COUNT(*) AS n
  FROM liver_tx
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  JOIN liver_tx l
    ON l.PERSON_ID = m.PERSON_ID
  WHERE m.MEASUREMENT_SOURCE_VALUE = 'transplant.2_warm_ischemia_time'
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
