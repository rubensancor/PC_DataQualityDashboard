/* PC_TX_KIDNEY_NO_BILIARY_01
   If transplant type is Kidney, type_surgical_biliary_anastomosis must not be recorded.

   Kidney transplant type identified by:
   - PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
   - PROCEDURE_CONCEPT_ID = 4322471
   Forbidden variable identified by:
   - PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis'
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
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
  JOIN kidney_tx k
    ON k.PERSON_ID = pr.PERSON_ID
  WHERE pr.PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis'
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
