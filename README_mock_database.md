# Mock OMOP CDM database for DataQualityDashboard (PROTECT-CHILD)

## Purpose of the mock database

This repository includes a **minimal OMOP CDM mock database** used for:

-   Developing and testing **custom PROTECT-CHILD data quality rules**
-   Validating the end-to-end DataQualityDashboard (DQD) workflow
-   Demonstrating the dashboard without relying on sensitive real patient data

The mock database is **not clinically meaningful** as a cohort.\
It is intentionally small and deterministic, designed to:

-   Silence standard DQD noise (coverage, concept existence, visit alignment)
-   Trigger a controlled subset of **custom rule violations**

------------------------------------------------------------------------

## Design principles

The mock CDM follows a few strict principles:

1.  **Minimum viable population**
    -   Exactly **3 patients**
    -   Exactly **1 visit per patient**
2.  **One record per table per person**
    -   For most clinical tables (drug, condition, measurement, observation)
    -   Enough to satisfy standard DQD denominator checks
3.  **Explicit mock concepts**
    -   Only a minimal set of rows is inserted into `CONCEPT`
    -   All `*_concept_id` values used elsewhere exist in `CONCEPT`
    -   Mock concepts use a dedicated ID range (e.g. `999xxxx`)
4.  **Clear separation between “signal” and “noise”**
    -   `PROCEDURE_OCCURRENCE` contains the clinically relevant scenario
    -   All other tables are populated only to avoid irrelevant DQD failures

------------------------------------------------------------------------

## Tables populated in the mock CDM

### `PERSON` (3 rows)

-   Three synthetic patients (`person_id = 1, 2, 3`)
-   Basic demographic concept IDs populated
-   Purpose: provide a stable denominator for all checks

------------------------------------------------------------------------

### `VISIT_OCCURRENCE` (3 rows)

-   One visit per patient
-   `visit_start_date = visit_end_date`
-   All downstream clinical records reference this visit
-   Purpose: avoid DQD checks related to event timing vs visit window

------------------------------------------------------------------------

### `OBSERVATION_PERIOD` (3 rows)

-   One observation period per patient
-   Covers the full mock study window
-   `period_type_concept_id` exists in `CONCEPT`
-   Purpose: satisfy mandatory DQD coverage checks

------------------------------------------------------------------------

### `PROCEDURE_OCCURRENCE` (3 rows — **core table**)

This table contains the **only clinically meaningful scenario** in the mock database.

-   Two transplant procedures for `person_id = 1`
-   One transplant procedure for `person_id = 3`
-   No procedures for `person_id = 2`

Transplant concepts used: - `4197300` – Kidney transplant (mock) - `4076862` – Liver transplant (mock)

This setup intentionally triggers the custom rule:

> **A patient must have at most one transplant procedure**
>
> **Kidney transplants must be recorded using laterality-specific procedures (left/right); generic kidney transplant code is not allowed (4197300).**

and serves as the reference example for PROTECT-CHILD custom checks.

------------------------------------------------------------------------

### Tables populated for coverage only (3 rows each)

The following tables are populated with **exactly one row per patient**, using mock concepts and aligned dates:

-   `CONDITION_OCCURRENCE`
-   `CONDITION_ERA`
-   `DRUG_EXPOSURE`
-   `DRUG_ERA`
-   `MEASUREMENT`
-   `OBSERVATION`

These records: - Do not represent real clinical meaning - Exist only to prevent standard DQD checks such as: - “Persons without DRUG_EXPOSURE” - “Persons without MEASUREMENT” - “Persons without CONDITION_OCCURRENCE”

------------------------------------------------------------------------

## Concept table (`CONCEPT`)

The mock CDM includes a **minimal concept vocabulary** (\~20 rows):

-   Demographic concepts (gender, ethnicity)
-   Visit type concepts
-   Observation period type concept
-   Mock domain concepts:
    -   Drug
    -   Condition
    -   Measurement
    -   Observation
    -   Unit
-   Mock transplant procedure concepts

All concept IDs referenced in other tables exist here, ensuring:

-   No “concept_id does not exist in CONCEPT” DQD failures
-   Full control over concept semantics

------------------------------------------------------------------------

## Temporal consistency

All date fields across clinical tables are:

-   Within the associated visit window
-   Within ±7 days of `visit_start_date`

This ensures that standard DQD plausibility checks related to timing do **not** generate noise in the dashboard.

------------------------------------------------------------------------

## What the mock database is *not*

The mock database is **not**:

-   A representative transplant cohort
-   Suitable for epidemiological analysis
-   Intended for benchmarking data quality levels

It is strictly a **technical and methodological artifact**.

------------------------------------------------------------------------

## Reproducing the mock database

### Requirements

-   Docker installed and running
-   File: `protectchild_mock.dump`

------------------------------------------------------------------------

### 1. Start PostgreSQL container

``` bash
docker run --name pg_protectchild_mock -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16
```

------------------------------------------------------------------------

### 2. Copy dump into container

``` bash
docker cp utils/protectchild_mock.dump pg_protectchild_mock:/tmp/protectchild_mock.dump
```

------------------------------------------------------------------------

### 3. Create database

``` bash
docker exec -e PGPASSWORD=postgres -it pg_protectchild_mock createdb -U postgres protectchild_mock
```

------------------------------------------------------------------------

### 4. Restore dump

``` bash
docker exec -e PGPASSWORD=postgres -it pg_protectchild_mock pg_restore -U postgres -d protectchild_mock --clean --if-exists /tmp/protectchild_mock.dump
```

------------------------------------------------------------------------

### Connection

-   Host: localhost
-   Port: 5432
-   Database: protectchild_mock
-   User: postgres
-   Password: postgres

Set these credentials in your `.Renviron` file (`DQD_DB_USER`, `DQD_DB_PASSWORD`; see `Renviron.example`) before running `run_dqd_mock_db.R`.

------------------------------------------------------------------------

## Expected outcome

When running DQD on the mock database:

-   **Standard DQD checks** should mostly PASS
-   **Custom PROTECT-CHILD rules** should:
    -   PASS for most patients
    -   FAIL for the intentionally violated transplant rule

This makes the mock database ideal for:

-   Development
-   Debugging
-   Demonstration
