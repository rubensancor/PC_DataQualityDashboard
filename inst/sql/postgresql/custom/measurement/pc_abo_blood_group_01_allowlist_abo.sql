/* PC_ABO_BLOOD_GROUP_01
   ABO blood group must be one of {A, B, AB, O}.
   Applies to BOTH patients and donors (roles are not distinguished in OMOP MEASUREMENT).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 3002529 (ABO group [Type] in Blood)
   - VALUE_AS_CONCEPT_ID allowed:
       36308333 = Group A
       36309587 = Group B
       36311267 = Group AB
       36309715 = Group O
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3002529
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3002529
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
    AND m.VALUE_AS_CONCEPT_ID NOT IN (36308333, 36309587, 36311267, 36309715)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
