/* PC_TX_INTRAOP_COMPLICATIONS_01
   Intraoperative complications must be restricted to the protocol-defined set
   (including a generic intraoperative complication concept for free-text "other").

   Records are identified using condition_source_value to trace the originating CRF variable.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_SOURCE_VALUE IN (
    'transplant.intraoperative_complications',
    'transplant.intraoperative_complications_other'
  )
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.CONDITION_OCCURRENCE c
  WHERE c.CONDITION_SOURCE_VALUE IN (
    'transplant.intraoperative_complications',
    'transplant.intraoperative_complications_other'
  )
    AND c.CONDITION_CONCEPT_ID IS NOT NULL
    AND c.CONDITION_CONCEPT_ID NOT IN (
      4308716,    -- Intraoperative hemorrhage
      4132549,    -- Injury of bile duct
      4308537,    -- Injury to blood vessel during surgery
      2000000031, -- Liver ischemia
      42538061    -- Generic intraoperative complication
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
