/* PC_DIAG_RENAL_DISEASE_02
   If CONDITION_SOURCE_VALUE indicates diag_renal_disease, the row must be marked
   as a primary diagnosis using condition_status_concept_id = 32902.

   The new OMOP mapping does not define a closed renal diagnosis CONDITION_CONCEPT_ID
   allowlist; the clinical diagnosis concept itself is supplied by the ETL.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_SOURCE_VALUE = 'patient.diag_renal_disease'
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_SOURCE_VALUE = 'patient.diag_renal_disease'
    AND COALESCE(c.CONDITION_STATUS_CONCEPT_ID, 0) <> 32902
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
