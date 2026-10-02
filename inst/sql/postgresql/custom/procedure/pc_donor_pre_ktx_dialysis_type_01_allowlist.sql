/* PC_DONOR_PRE_KTX_DIALYSIS_01
   Donor pre-KTx dialysis type must be restricted to:
   - Hemodialysis
   - Peritoneal dialysis

   Records are identified using procedure_source_value to trace
   the originating CRF variable.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'donor.pre_ktx_dialysis_type'
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'donor.pre_ktx_dialysis_type'
    AND p.PROCEDURE_CONCEPT_ID NOT IN (
      4120120, -- Hemodialysis
      4324124  -- Peritoneal dialysis
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
