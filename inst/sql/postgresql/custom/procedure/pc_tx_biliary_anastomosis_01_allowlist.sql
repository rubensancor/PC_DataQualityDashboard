/* PC_TX_BILIARY_ANASTOMOSIS_01
   Type of surgical biliary anastomosis must be restricted to the protocol-defined set.

   Records are identified using procedure_source_value to trace the originating CRF variable.
*/

WITH denom AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis'
),
viol AS (
  SELECT COUNT(*) AS n
  FROM @cdmDatabaseSchema.PROCEDURE_OCCURRENCE p
  WHERE p.PROCEDURE_SOURCE_VALUE = 'transplant.type_surgical_biliary_anastomosis'
    AND p.PROCEDURE_CONCEPT_ID NOT IN (
      2000000017, -- Duct-to-Duct Anastomosis
      37151270,   -- Choledochocholedochostomy
      2000000018, -- Hepaticocholedochostomy
      2000000019, -- Bilioenteric Anastomosis
      4200500     -- Roux-en-Y hepaticojejunostomy
    )
)
SELECT
  (SELECT n FROM viol)  AS num_violated_rows,
  (SELECT n FROM denom) AS num_denominator_rows,
  1.0 * (SELECT n FROM viol)
    / NULLIF((SELECT n FROM denom), 0) AS pct_violated_rows;

