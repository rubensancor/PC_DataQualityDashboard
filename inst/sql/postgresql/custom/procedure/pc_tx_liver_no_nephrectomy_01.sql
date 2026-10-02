/* PC_TX_LIVER_NO_NEPHRECTOMY_01
   If transplant type is Liver, nephrectomy_original_kidney must not be recorded.

   Liver transplant type identified by:
   - PROCEDURE_SOURCE_VALUE = 'transplant.tx_type'
   - PROCEDURE_CONCEPT_ID = 4076862
   Forbidden variable identified by:
   - PROCEDURE_SOURCE_VALUE = 'patient.nephrectomy_original_kidney'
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
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE pr
  JOIN liver_tx l
    ON l.PERSON_ID = pr.PERSON_ID
  WHERE pr.PROCEDURE_SOURCE_VALUE = 'patient.nephrectomy_original_kidney'
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
