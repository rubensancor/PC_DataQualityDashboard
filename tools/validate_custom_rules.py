import csv
import pathlib
import re
import sys


ROOT = pathlib.Path(__file__).resolve().parents[1]
CUSTOM_CSV = ROOT / "inst" / "csv" / "custom_checkDescriptions.csv"
RULES_CATALOG = ROOT / "inst" / "sql" / "postgresql" / "custom" / "rules_catalog.csv"
SQL_ROOT = ROOT / "inst" / "sql" / "postgresql" / "custom"


EXPECTED_RULES = {
    "pc_clinical_body_size_01_required_weight_height",
    "pc_lab_result_01_required_value_unit",
    "pc_microbiology_01_required_result",
    "pc_tx_02_required_type_and_date",
    "pc_primary_diagnosis_01_required",
    "pc_tx_ischemia_time_01_required_cold_warm",
    "pc_tx_surgical_info_01_required_weight_ratio_vessel_mismatch",
    "pc_vitals_bp_01_dbp_not_greater_sbp",
    "pc_vitals_01_required_core_values",
    "pc_immunology_abo_rh_01_required",
    "pc_pra_02_required_max_last",
}


def read_csv(path):
    with path.open(newline="", encoding="utf-8") as handle:
        return list(csv.DictReader(handle))


def main():
    errors = []
    custom = read_csv(CUSTOM_CSV)
    catalog = read_csv(RULES_CATALOG)

    custom_rule_ids = {row["rule_id"] for row in custom}
    catalog_rule_ids = {row["rule_id"] for row in catalog}

    if len({row["checkName"] for row in custom}) != len(custom):
        errors.append("custom_checkDescriptions.csv contains duplicate checkName values")
    if len(catalog_rule_ids) != len(catalog):
        errors.append("rules_catalog.csv contains duplicate rule_id values")
    if any(None in row for row in catalog):
        errors.append("rules_catalog.csv contains rows with extra columns")

    missing_from_catalog = sorted(custom_rule_ids - catalog_rule_ids)
    if missing_from_catalog:
        errors.append("Active custom rules missing from rules_catalog.csv: " + ", ".join(missing_from_catalog))

    invalid_categories = [
        f"{row['checkName']}={row['kahnCategory']}"
        for row in custom
        if row["kahnCategory"] not in {"Conformance", "Plausibility", "Completeness"}
    ]
    if invalid_categories:
        errors.append("Invalid Kahn categories: " + ", ".join(invalid_categories))

    missing_rule_prefix = [
        row["checkName"]
        for row in custom
        if not re.match(r"^Rules?\s+(0\.\d+|\d)", row["checkDescription"])
    ]
    if missing_rule_prefix:
        errors.append("Descriptions missing Rule/Rules prefix: " + ", ".join(missing_rule_prefix))

    template_mentions = [
        row["checkName"]
        for row in custom
        if re.search(r"Template rules?", row["checkDescription"], flags=re.IGNORECASE)
    ]
    if template_mentions:
        errors.append("Descriptions still mention Template rule(s): " + ", ".join(template_mentions))

    missing_sql = [
        f"{row['checkName']} -> {row['sqlFile']}"
        for row in custom
        if not (ROOT / "inst" / row["sqlFile"]).exists()
    ]
    if missing_sql:
        errors.append("Missing SQL files: " + ", ".join(missing_sql))

    placeholder_hits = []
    for sql_file in SQL_ROOT.rglob("*.sql"):
        text = sql_file.read_text(encoding="utf-8", errors="ignore")
        if re.search(r"TODO|FIXME|123456789|987654321|987654322", text):
            placeholder_hits.append(str(sql_file.relative_to(ROOT)))
    if placeholder_hits:
        errors.append("Placeholder text remains in SQL: " + ", ".join(placeholder_hits))

    missing_expected = sorted(EXPECTED_RULES - custom_rule_ids)
    if missing_expected:
        errors.append("Expected project rules are not active: " + ", ".join(missing_expected))

    print(f"custom rows: {len(custom)}")
    print(f"catalog rows: {len(catalog)}")
    print("categories:")
    for category in ("Conformance", "Plausibility", "Completeness"):
        print(f"  {category}: {sum(1 for row in custom if row['kahnCategory'] == category)}")
    catalog_only = sorted(catalog_rule_ids - custom_rule_ids)
    if catalog_only:
        print("catalog-only inactive rows: " + ", ".join(catalog_only))

    if errors:
        print("errors:")
        for error in errors:
            print(f"  - {error}")
        return 1

    print("errors: none")
    return 0


if __name__ == "__main__":
    sys.exit(main())
