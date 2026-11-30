/* PC_DONOR_AGE_01
   Violations: donors with derived age at donation outside [0, 99].
*/

WITH recipient_tx AS (
  SELECT
    p.PERSON_ID AS recipient_person_id,
    MIN(p.PROCEDURE_DATE) AS transplant_date
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_DATE IS NOT NULL
    AND p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471)
  GROUP BY p.PERSON_ID
),
donor_links AS (
  SELECT
    fr.FACT_ID_1 AS recipient_person_id,
    fr.FACT_ID_2 AS donor_person_id
  FROM @cdmDatabaseSchema.FACT_RELATIONSHIP fr
  WHERE fr.RELATIONSHIP_CONCEPT_ID = 2000000007
),
donor_age_rows AS (
  SELECT
    dl.donor_person_id,
    dl.recipient_person_id,
    rt.transplant_date,
    d.YEAR_OF_BIRTH,
    (EXTRACT(YEAR FROM rt.transplant_date) - d.YEAR_OF_BIRTH) AS donor_age
  FROM donor_links dl
  JOIN recipient_tx rt
    ON rt.recipient_person_id = dl.recipient_person_id
  JOIN @cdmDatabaseSchema.PERSON d
    ON d.PERSON_ID = dl.donor_person_id
  WHERE d.YEAR_OF_BIRTH IS NOT NULL
)
SELECT
  recipient_person_id AS person_id,  -- the cohort subject, for cohort runs
  donor_person_id,
  recipient_person_id,
  transplant_date,
  year_of_birth,
  donor_age
FROM donor_age_rows
WHERE donor_age < 0 OR donor_age > 99;
