/* PC_TX_TYPE_01
   Transplant type must match one of these allowed patterns per person:

   - Liver-only:   liver_tx_count = 1 AND kidney_tx_count = 0
   - Kidney-only:  liver_tx_count = 0 AND kidney_tx_count >= 1
   - Combined:     liver_tx_count = 1 AND kidney_tx_count >= 1

   Where:
   - Liver transplant procedure_concept_id = 4076862
   - Kidney transplant procedure_concept_id = 4322471
*/

WITH tx_counts AS (
  SELECT
    p.PERSON_ID,
    SUM(CASE WHEN p.PROCEDURE_CONCEPT_ID = 4076862 THEN 1 ELSE 0 END) AS liver_tx_count,
    SUM(CASE WHEN p.PROCEDURE_CONCEPT_ID = 4322471 THEN 1 ELSE 0 END) AS kidney_tx_count
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
  GROUP BY p.PERSON_ID
),
denom AS (
  SELECT COUNT(*) AS n
  FROM tx_counts
),
viol AS (
  SELECT COUNT(*) AS n
  FROM tx_counts
  WHERE NOT (
    (liver_tx_count = 1 AND kidney_tx_count = 0) OR
    (liver_tx_count = 0 AND kidney_tx_count >= 1) OR
    (liver_tx_count = 1 AND kidney_tx_count >= 1)
  )
  OR liver_tx_count > 1
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
