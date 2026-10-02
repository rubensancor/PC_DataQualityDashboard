/* PC_VISIT_TYPE_01
   Visit rows must use the outpatient visit concept introduced in OMOP v1.2.01.

   The specific trial visit label is represented separately in OBSERVATION:
   - 2000000002 = Pre-transplant visit
   - 4081745    = Follow-up 1 month
   - 44789369   = Follow-up 3 months
   - 4103967    = Follow-up 6 months
   - 4081746    = Follow-up 1 year
   - 44789049   = Follow-up 2 years
   - 2000000003 = Clinical event visit
   - 2000000004 = Termination visit
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.VISIT_OCCURRENCE v
  WHERE v.VISIT_CONCEPT_ID IS NOT NULL
    AND (
      v.VISIT_CONCEPT_ID <> 9202
      OR NOT EXISTS (
        SELECT 1
        FROM @cdmDatabaseSchema.OBSERVATION o
        WHERE o.VISIT_OCCURRENCE_ID = v.VISIT_OCCURRENCE_ID
          AND o.OBSERVATION_CONCEPT_ID IN (
            2000000002, 4081745, 44789369, 4103967,
            4081746, 44789049, 2000000003, 2000000004
          )
      )
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
