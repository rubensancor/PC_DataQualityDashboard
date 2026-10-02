/* PC_DONOR_AGE_01
   Donor age at donation must be 0-99.
   donor_age = year(transplant_date) - donor_year_of_birth

   Donor is stored as PERSON and linked to recipient via FACT_RELATIONSHIP:
   relationship_concept_id = 2000000007 (patient -> donor)
*/

WITH recipient_tx AS (
  SELECT
    p.PERSON_ID AS recipient_person_id,
    MIN(p.PROCEDURE_DATE) AS transplant_date
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_DATE IS NOT NULL
    AND p.PROCEDURE_CONCEPT_ID IN (4076862, 4322471) -- liver tx, kidney tx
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
),
denom AS (
  SELECT COUNT(*) AS n
  FROM donor_age_rows
),
viol AS (
  SELECT COUNT(*) AS n
  FROM donor_age_rows
  WHERE donor_age < 0 OR donor_age > 99
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol) / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;
