/* PC_DONOR_LIVER_TYPE_01
   Donor liver graft type must be Entire (whole graft) or Partial.

   OMOP v1.2.01:
   - MEASUREMENT_CONCEPT_ID = 3044734 (Graft portion Liver)
   - VALUE_AS_CONCEPT_ID allowed:
       4114660 = Entire
       4116993 = Partial
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3044734
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3044734
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
    AND m.VALUE_AS_CONCEPT_ID NOT IN (4114660, 4116993)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
