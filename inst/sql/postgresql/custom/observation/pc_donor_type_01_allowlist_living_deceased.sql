/* PC_DONOR_TYPE_01
   Donor type must be Living or Deceased.

   OMOP mapping:
   - OBSERVATION_CONCEPT_ID = 2000000016 (Type of donor)
   - VALUE_AS_CONCEPT_ID allowed:
       45885109 = Living
       45885033 = Deceased
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION o
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000016
    AND o.VALUE_AS_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.OBSERVATION o
  WHERE o.OBSERVATION_CONCEPT_ID = 2000000016
    AND o.VALUE_AS_CONCEPT_ID IS NOT NULL
    AND o.VALUE_AS_CONCEPT_ID NOT IN (45885109, 45885033)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
