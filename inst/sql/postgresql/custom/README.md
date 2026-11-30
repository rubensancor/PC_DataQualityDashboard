---
editor_options: 
  markdown: 
    wrap: 72
---

# Writing custom SQL rules (PostgreSQL)

This document describes how to implement **custom PROTECT-CHILD data
quality rules** as SQL files compatible with the DataQualityDashboard
custom runner.

------------------------------------------------------------------------

## Folder structure

```         
custom/
├── rules_catalog.csv
├── procedure/
├── measurement/
├── observation/
└── ...
```

Each subfolder corresponds to an OMOP CDM table or domain.

------------------------------------------------------------------------

## Rule file types

### 1. `*_violations.sql` (mandatory)

This file is **executed by the custom runner**.

Requirements: - Valid PostgreSQL SQL - Returns **one row per violating
record** - Returns a **`person_id`** column: the patient the violation
belongs to (alias it when the rule names it otherwise, e.g.
`recipient_person_id AS person_id`). Cohort runs keep only the rows whose
`person_id` is in the cohort, and a rule without it fails as `ERROR`. -
Read-only (no INSERT/UPDATE/DELETE)

Example:

``` sql
SELECT
  person_id,
  procedure_occurrence_id
FROM @cdmDatabaseSchema.procedure_occurrence
GROUP BY person_id
HAVING COUNT(*) > 1;
```

------------------------------------------------------------------------

### 2. Optional companion `*.sql`

May be used for: - Documentation - Exploratory queries - Denominator
logic

Not executed automatically.

------------------------------------------------------------------------

## Placeholders

You may use SqlRender placeholders:

-   `@cdmDatabaseSchema`
-   `@resultsDatabaseSchema`

These are rendered automatically before execution.

------------------------------------------------------------------------

## Output formats

### Row-level violations (recommended)

Return one row per violation.

The runner counts rows and marks the rule as FAIL if count \> 0.

------------------------------------------------------------------------

### Ratio-style output (advanced)

If the SQL returns:

-   `num_violated_rows`
-   `num_denominator_rows`
-   `pct_violated_rows`

These values are used directly.

Example:

``` sql
SELECT
  COUNT(*) FILTER (WHERE value < 0) AS num_violated_rows,
  COUNT(*) AS num_denominator_rows,
  COUNT(*) FILTER (WHERE value < 0)::float / COUNT(*) AS pct_violated_rows
FROM @cdmDatabaseSchema.measurement;
```

------------------------------------------------------------------------

## Naming conventions

Recommended:

```         
pc_<domain>_<number>_<short_description>
```

Examples: - `pc_tx_01_single_transplant` - `pc_pra_max_01_range_0_100`

The prefix must match `rule_id` in `rules_catalog.csv`.

------------------------------------------------------------------------

## Common pitfalls

-   Using SQL Server syntax (`GETDATE`, `DATEADD`)
-   Forgetting `@cdmDatabaseSchema`
-   Returning aggregated rows without identifiers

------------------------------------------------------------------------

## Design philosophy

Custom rules encode **project-specific knowledge**. Generic OMOP checks
should remain in standard DQD.
