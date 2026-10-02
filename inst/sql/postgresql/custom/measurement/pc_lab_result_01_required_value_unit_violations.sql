/* PC_LAB_RESULT_01_REQUIRED_VALUE_UNIT
   Rule 73.
   Lab measurements that are present must have both result value and unit.

   OMOP v1.2.01 assumptions:
   - lab_result.value maps to MEASUREMENT.value_as_number.
   - lab_result.unit maps to MEASUREMENT.unit_concept_id.
   - "Done/Not Done" status is not represented in OMOP; a present measurement
     row is treated as a completed lab result.
*/

SELECT
  m.person_id,
  m.measurement_id,
  m.measurement_concept_id,
  m.measurement_date,
  m.value_as_number,
  m.unit_concept_id,
  m.measurement_source_value
FROM @cdmDatabaseSchema.MEASUREMENT m
WHERE m.measurement_concept_id IN (
  3016723, 3020564, 3024561, 3034485, 46236949, 3023183, 3022592,
  3013721, 3026217, 3028110, 3006916, 3033836, 3010421, 3024232,
  3018913, 3000620, 3017766, 3032503, 3005162, 3019900, 3027114,
  3015185, 3022907, 3029719, 46236952, 3030366, 3027597, 3028638,
  3037110, 3018251, 36304157, 3026910, 3004501, 3013826, 3012336,
  3034639, 3004410, 3006576, 3023314, 3000963, 3007164, 3005719,
  3028026, 3007242, 3007359, 3022217, 40762125, 3047181, 3016436,
  3018095, 4234268, 4179789, 4015457, 37170564, 44790054, 44790056,
  2000000049, 2000000050, 4189395, 3019198, 37399254, 3017732,
  37398605, 3007090, 3007461, 3005456, 21490733, 3045462, 3034426,
  4141751, 37170628, 3026361, 37208985, 3016293, 3019550, 3000285,
  3028833, 40757494, 4119650, 3022038, 42868692, 1469591, 3034204,
  3020779, 3037556, 3026493, 3006661, 3018133, 3007733, 3017250,
  3009508, 3026729, 3022229, 3016038, 3002582, 3003181, 4308739
)
  AND (
    m.value_as_number IS NULL
    OR COALESCE(m.unit_concept_id, 0) = 0
  );
