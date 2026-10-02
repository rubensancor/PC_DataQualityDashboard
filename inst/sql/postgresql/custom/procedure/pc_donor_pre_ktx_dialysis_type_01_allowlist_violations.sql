/* PC_DONOR_PRE_KTX_DIALYSIS_01
   Violations: donor pre-KTx dialysis procedures outside the allowed set
   (Hemodialysis, Peritoneal dialysis).
*/

SELECT
  p.PERSON_ID,
  p.PROCEDURE_OCCURRENCE_ID,
  p.PROCEDURE_CONCEPT_ID,
  p.PROCEDURE_DATE,
  p.PROCEDURE_SOURCE_VALUE
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
WHERE p.PROCEDURE_SOURCE_VALUE = 'donor.pre_ktx_dialysis_type'
  AND p.PROCEDURE_CONCEPT_ID NOT IN (
    4120120,
    4324124
  );
