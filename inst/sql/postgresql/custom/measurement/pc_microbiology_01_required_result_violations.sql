/* PC_MICROBIOLOGY_01_REQUIRED_RESULT
   Rules 20-25 and 51-65.
   Microbiology measurements that are present must carry a result.

   OMOP v1.2.01 assumptions:
   - Presence/boolean microbiology tests use value_as_concept_id.
   - Quantitative viral load tests use value_as_number.
   - Missing source test/status cannot be detected because Done/Not Done status
     is not represented in the OMOP mapping.
*/

SELECT
  m.person_id,
  m.measurement_id,
  m.measurement_concept_id,
  m.measurement_date,
  m.value_as_number,
  m.value_as_concept_id,
  m.measurement_source_value
FROM @cdmDatabaseSchema.MEASUREMENT m
WHERE m.measurement_concept_id IN (
  3012570, 3037329, 3033477, 3012732, 3006585, 3021849, 3021884,
  3013332, 3012887, 3032435, 3032993, 3006410, 3008321, 3020134,
  3010761, 3040947, 3036242, 36203755, 3028979, 3022386, 3016065,
  40766205, 3029226, 3029173, 1091792, 4107893, 4024509
)
  AND m.value_as_number IS NULL
  AND COALESCE(m.value_as_concept_id, 0) = 0;
