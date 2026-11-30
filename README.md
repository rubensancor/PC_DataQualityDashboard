# DataQualityDashboard (fork) – PROTECT-CHILD custom rules

## Overview

This repository is a **fork of the OHDSI DataQualityDashboard** (based on v2.8.6) extended to support **project-specific data quality rules** developed within the **PROTECT-CHILD** project (*A PRivacy-prOTecting Environment for Child Transplants*).

The goal of this fork is to allow the execution and visualisation of:

-   Standard OMOP / OHDSI DataQualityDashboard (DQD) checks
-   **Custom PROTECT-CHILD rules**, covering:
    -   Clinical plausibility constraints
    -   Trial design assumptions
    -   Transplant-specific conformance rules

The custom PROTECT-CHILD rules implement the data quality checks identified by the project clinicians, as collected in the [PROTECT-CHILD data quality checks spreadsheet](https://docs.google.com/spreadsheets/d/12h4AOdNXUKVJaYagSO2K4HL9O2O34wmMB3WPe6afGDw/edit?gid=0#gid=0).

All results (standard + custom) are integrated into the **same results table and dashboard**.

The original upstream README is kept in [`README_DQD.md`](README_DQD.md).

------------------------------------------------------------------------

## Requirements

-   R (≥ 4.1 recommended) and Java (JDK 8 or later, needed by `DatabaseConnector`)
-   R packages: `DatabaseConnector`, `SqlRender`, `ParallelLogger`, `dplyr`, `jsonlite`, `readr`, `stringr`, `plyr`, `rJava`, and `shiny` to view the dashboard
-   A **PostgreSQL** OMOP CDM database (see [Database support](#database-support))
-   Optional: Docker, to run the mock database (see [`README_mock_database.md`](README_mock_database.md))

------------------------------------------------------------------------

## Installation and setup

1.  Clone this repository and install the package from the repository root:

    ``` r
    install.packages("remotes")
    remotes::install_local(".", force = TRUE)
    ```

2.  Create your local environment file from the template and adjust it:

    ``` bash
    cp Renviron.example .Renviron
    ```

    | Variable | Purpose |
    |----|----|
    | `DATABASECONNECTOR_JAR_FOLDER` | Folder holding the JDBC drivers |
    | `DQD_DB_USER` | Database user |
    | `DQD_DB_PASSWORD` | Database password |

    `.Renviron` is git-ignored. **Database credentials are never stored in `config/*.json`.**

3.  Download the PostgreSQL JDBC driver (once):

    ``` r
    DatabaseConnector::downloadJdbcDrivers("postgresql", pathToDriver = Sys.getenv("DATABASECONNECTOR_JAR_FOLDER"))
    ```

4.  Set the connection details (server, port, schemas) of your database in `config/dqd_config_example.json`, or use `config/dqd_config_mock.json` for the mock database.

------------------------------------------------------------------------

## Running DQD + custom rules

-   **Mock database** (runs all checks, exports the results to JSON and opens the dashboard):

    ``` r
    source("run_dqd_mock_db.R")
    ```

    See [`README_mock_database.md`](README_mock_database.md) for how to start the mock database.

-   **Your own database, SQL-only mode** (generates all SQL into `outputs/` without connecting to a database):

    ``` r
    source("run_dqd.R")
    ```

To execute against your own database, use `run_dqd_mock_db.R` as a template and point it to your configuration file.

-   **On a cohort**: pass the same `cohortDefinitionId` (and, if needed, `cohortDatabaseSchema` and `cohortTableName`) to `executeDqChecks()` and `.runCustomChecks()`. The custom rules then report only the violations of the cohort's subjects (`person_id` in the cohort table).

-   **Without writing to the database**: `.runCustomChecks(..., writeToTable = FALSE)` leaves `dqdashboard_results` untouched and returns the custom rule results as a data frame (one row per rule, the same fields as `executeDqChecks()`' `CheckResults`), as `executeDqChecks(..., writeToTable = FALSE)` does for the standard checks.

------------------------------------------------------------------------

## Viewing the custom rules in the dashboard

Custom rules appear in the **Results** tab together with the standard checks. To show only them, select **`Custom`** in the **SUBCATEGORY** column filter. The rule identifier (`pc_...`) is shown in the **CHECK** column, which is hidden by default and can be enabled with the *Column visibility* button.

-   `FAIL` = violations found
-   `ERROR` = SQL execution error (not a data failure); the database error message is shown in the check details

------------------------------------------------------------------------

## High-level workflow for new rules

1.  Write custom SQL rules (`*.sql` and `*_violations.sql`)
2.  Register rule metadata in `rules_catalog.csv`
3.  Generate a DQD-compatible check description CSV
4.  Reinstall the package
5.  Run DQD + custom rules
6.  Visualise results in the DataQualityDashboard

------------------------------------------------------------------------

## Repository structure (relevant parts)

```         
inst/
├── csv/
│   └── custom_checkDescriptions.csv
└── sql/
    └── postgresql/
        └── custom/
            ├── rules_catalog.csv
            ├── procedure/
            │   ├── pc_tx_01_single_transplant_per_patient.sql
            │   └── pc_tx_01_single_transplant_per_patient_violations.sql
            ├── measurement/
            └── ...
R/runCustomChecks.R           custom rules runner
config/                       connection settings (no credentials)
scripts/                      catalog generation and output helpers
tools/                        custom rule catalog validators
utils/protectchild_mock.dump  synthetic mock OMOP CDM database
```

------------------------------------------------------------------------

## Step-by-step: how to add and run a new custom rule

### 1. Create the SQL rule files

For each rule, create **a pair of SQL files** under:

```         
inst/sql/postgresql/custom/<domain>/
```

-   `<rule>.sql` (optional helper or documentation SQL)
-   `<rule>_violations.sql` (**mandatory**; returns violating rows)

Only `*_violations.sql` files are discovered and executed automatically.

------------------------------------------------------------------------

### 2. Register the rule in `rules_catalog.csv`

Add one row per rule to:

```         
inst/sql/postgresql/custom/rules_catalog.csv
```

Example:

``` csv
rule_id,source_rule,desc
pc_tx_01_single_transplant_per_patient,Conformance,"Rule 0.32: A patient must have at most one transplant in the clinical trial"
```

------------------------------------------------------------------------

### 3. Generate `custom_checkDescriptions.csv`

From the repository root, run the script that scans the SQL files and enriches them with the catalog metadata:

``` r
source("scripts/create_custom_checkDescriptions.R")
```

This generates:

```         
inst/csv/custom_checkDescriptions.csv
```

You can validate the catalog with `tools/validate_custom_rules_catalog.R` or `python tools/validate_custom_rules.py`.

------------------------------------------------------------------------

### 4. Reinstall the package

DataQualityDashboard reads the SQL and CSV files from the **installed package**, so reinstall it after any change:

``` r
remotes::install_local(".", force = TRUE)
```

> Rule of thumb: **add SQL → regenerate CSV → reinstall package → run DQD**.

------------------------------------------------------------------------

### 5. Run DQD + custom rules

See [Running DQD + custom rules](#running-dqd--custom-rules).

------------------------------------------------------------------------

## Database support

Custom PROTECT-CHILD rules are currently implemented for **PostgreSQL only** (`inst/sql/postgresql/custom/`). The standard DQD checks keep the multi-platform support of the upstream package.

------------------------------------------------------------------------

## Known limitations

-   **`% RECORDS` is 0% for custom rules.** The executed `*_violations.sql` files return the violating rows, so the runner only records the *number* of violated rows: no denominator is defined, and the percentage column in the dashboard shows 0% even when the rule fails. Use the `FAIL` status and the number of violated rows shown in the check details instead. (The runner does record a percentage if a `*_violations.sql` returns `num_violated_rows`, `num_denominator_rows` and `pct_violated_rows` columns, but no current rule does.)
-   Custom rules have no failure thresholds: any violation makes the rule `FAIL`.
-   On a cohort, a rule that returns `num_violated_rows` instead of violating rows cannot be filtered and reports `ERROR`.
-   Custom rules are reported at `TABLE` level, regardless of the `checkLevels` argument of `executeDqChecks()`.

------------------------------------------------------------------------

## Further documentation

-   [`inst/sql/postgresql/custom/README.md`](inst/sql/postgresql/custom/README.md): detailed guidance on writing custom SQL rules
-   [`README_mock_database.md`](README_mock_database.md): the synthetic mock OMOP CDM database
-   [`README_DQD.md`](README_DQD.md): upstream DataQualityDashboard documentation

------------------------------------------------------------------------

## License

This fork is distributed under the [Apache License 2.0](LICENSE), the same license as the upstream [OHDSI DataQualityDashboard](https://github.com/OHDSI/DataQualityDashboard), on which it is based.
