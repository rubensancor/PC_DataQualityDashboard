/* PC_IMMUNOLOGY_ABO_RH_01_REQUIRED
   Rules 27 and 66.
   PERSON records are expected to have ABO blood group and Rh factor.

   OMOP-new assumptions:
   - ABO blood group: MEASUREMENT.measurement_concept_id = 3002529.
   - Rh factor: MEASUREMENT.measurement_concept_id = 3003310.
   - Donors are also represented as PERSON records and linked via
     FACT_RELATIONSHIP. The old OMOP mapping does not reliably distinguish
     recipient and donor roles in these measurements.
*/

WITH persons AS (
  SELECT person_id
  FROM @cdmDatabaseSchema.PERSON
),
immunology AS (
  SELECT
    person_id,
    SUM(CASE WHEN measurement_concept_id = 3002529 AND value_as_concept_id IS NOT NULL THEN 1 ELSE 0 END) AS abo_rows,
    SUM(CASE WHEN measurement_concept_id = 3003310 AND value_as_concept_id IS NOT NULL THEN 1 ELSE 0 END) AS rh_rows
  FROM @cdmDatabaseSchema.MEASUREMENT
  GROUP BY person_id
)
SELECT
  p.person_id,
  COALESCE(i.abo_rows, 0) AS abo_rows,
  COALESCE(i.rh_rows, 0) AS rh_rows
FROM persons p
LEFT JOIN immunology i
  ON i.person_id = p.person_id
WHERE COALESCE(i.abo_rows, 0) = 0
   OR COALESCE(i.rh_rows, 0) = 0;
