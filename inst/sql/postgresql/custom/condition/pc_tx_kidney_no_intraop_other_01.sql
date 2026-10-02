/* PC_TX_KIDNEY_NO_INTRAOP_OTHER_01
   If transplant type is Kidney, intraoperative_complications_other must not be recorded.

   Kidney transplant type identified by:
   - PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
   - PROCEDURE_CONCEPT_ID = 4322471
   Forbidden variable identified by:
   - CONDITION_SOURCE_VALUE = 'transplant.intraoperative_complications_other'
*/

WITH kidney_tx AS (
  SELECT DISTINCT p.PERSON_ID
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
    AND p.PROCEDURE_CONCEPT_ID = 4322471
),
denom AS (
  SELECT COUNT(*) AS n
  FROM kidney_tx
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  JOIN kidney_tx k
    ON k.PERSON_ID = c.PERSON_ID
  WHERE c.CONDITION_SOURCE_VALUE = 'transplant.intraoperative_complications_other'
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
