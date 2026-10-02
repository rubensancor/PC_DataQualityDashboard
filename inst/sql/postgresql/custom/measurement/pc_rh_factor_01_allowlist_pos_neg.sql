/* PC_RH_FACTOR_01
   Rh factor must be one of {Positive, Negative}.
   Applies to BOTH patients and donors (roles are not distinguished in OMOP MEASUREMENT).

   OMOP mapping:
   - MEASUREMENT_CONCEPT_ID = 3003310 (Rh [Type] in Blood)
   - VALUE_AS_CONCEPT_ID allowed:
       45884084 = Positive
       45878583 = Negative
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3003310
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.MEASUREMENT m
  WHERE m.MEASUREMENT_CONCEPT_ID = 3003310
    AND m.VALUE_AS_CONCEPT_ID IS NOT NULL
    AND m.VALUE_AS_CONCEPT_ID NOT IN (45884084, 45878583)
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
