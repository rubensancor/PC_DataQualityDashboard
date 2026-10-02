/* PC_TX_02_REQUIRED_TYPE_AND_DATE
   Rules 2 and 11.
   Each PERSON is expected to have a transplant procedure with a transplant type
   concept and procedure date.

   OMOP-new assumptions:
   - Liver transplant: procedure_concept_id = 4076862
   - Kidney transplant: procedure_concept_id = 4322471
*/

WITH persons AS (
  SELECT person_id
  FROM @cdmDatabaseSchema.PERSON
),
tx AS (
  SELECT
    person_id,
    COUNT(*) AS tx_rows,
    SUM(CASE WHEN procedure_concept_id IN (4076862, 4322471) THEN 1 ELSE 0 END) AS tx_type_rows,
    SUM(CASE WHEN procedure_concept_id IN (4076862, 4322471)
              AND procedure_date IS NOT NULL THEN 1 ELSE 0 END) AS tx_date_rows
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE
  GROUP BY person_id
)
SELECT
  p.person_id,
  COALESCE(t.tx_rows, 0) AS tx_rows,
  COALESCE(t.tx_type_rows, 0) AS tx_type_rows,
  COALESCE(t.tx_date_rows, 0) AS tx_date_rows
FROM persons p
LEFT JOIN tx t
  ON t.person_id = p.person_id
WHERE COALESCE(t.tx_type_rows, 0) = 0
   OR COALESCE(t.tx_date_rows, 0) = 0;
