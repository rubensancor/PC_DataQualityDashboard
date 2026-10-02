/* PC_TX_BILIARY_ANASTOMOSIS_01
   Violations: biliary anastomosis procedures outside the protocol-defined set.
*/

SELECT
  p.PERSON_ID,
  p.PROCEDURE_OCCURRENCE_ID,
  p.PROCEDURE_CONCEPT_ID,
  p.PROCEDURE_DATE,
  p.PROCEDURE_SOURCE_VALUE
FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis'
  AND p.PROCEDURE_CONCEPT_ID NOT IN (
    2000000017,
    37151270,
    2000000018,
    2000000019,
    4200500
  );
