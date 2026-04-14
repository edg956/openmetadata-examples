# Reproducing Issue #24636: dbt Test Case Ingestion Failures with Unity Catalog

This dbt project contains test models designed to reproduce the issue where dbt test case ingestion fails for Unity Catalog with "Invalid column name" errors.

## Issue Description

When running dbt tests with Unity Catalog, test case ingestion fails with errors like:
```
Failed to ingest CreateTestCaseRequest [relationships_un_rueckerstattungen_medis_base_PersonNr__PartnerNr__ref_un_person_base_] due to api request failure: Invalid column name PersonNr
```

The same issue was fixed for Snowflake in PR #23910 by making column validation case-insensitive, but it still occurs with Unity Catalog.

## Test Models

### 1. `un_person_base.sql`
- Base table with mixed-case column: `PartnerNr`
- Tests: unique, not_null

### 2. `un_rueckerstattungen_medis_base.sql`
- Table with mixed-case column: `PersonNr`
- Tests:
  - `unique` test on `PersonNr`
  - `not_null` test on `PersonNr`
  - **Relationship test**: `PersonNr` references `un_person_base(PartnerNr)` - **This reproduces the issue**

### 3. `un_abrechnungsposition_cur.sql`
- Table with mixed-case column: `dp_AbrechnungspositionHK` (with underscore prefix)
- Tests: unique, not_null - **This also reproduces the issue with mixed-case columns**

## Setup Instructions

### Prerequisites
- Databricks workspace with Unity Catalog enabled
- dbt-databricks installed: `pip install dbt-databricks`
- Personal Access Token from Databricks

#### Guides
- [OpenMetadata Docs for Unity Catalog](https://docs.open-metadata.org/v1.12.x/connectors/database/unity-catalog)
- [OpenMetadata Docs for `dbt`](https://docs.open-metadata.org/v1.12.x/connectors/database/dbt)

### Steps

1. **Configure dbt connection**
   ```bash
   # Copy and edit the sample profiles file
   cp profiles.yml.sample profiles.yml

   # Edit profiles.yml with your Databricks credentials:
   # - CATALOG_NAME: Your Unity Catalog name
   # - SCHEMA_NAME: Your schema name
   # - WORKSPACE_HOSTNAME: Your workspace hostname
   # - WAREHOUSE_ID: Your SQL warehouse ID
   # - YOUR_PERSONAL_ACCESS_TOKEN: Your Databricks PAT
   ```

2. **Test the connection**
   ```bash
   dbt debug
   ```

3. **Run the models**
   ```bash
   dbt run
   ```

4. **Run the tests** (generates manifest.json and run_results.json)
   ```bash
   dbt test
   ```

5. **Configure OpenMetadata dbt ingestion**
   - Point to the manifest.json at: `Issue24636/target/manifest.json`
   - Point to the run_results.json at: `Issue24636/target/run_results.json`
   - Select your Unity Catalog service as the source

6. **Run dbt ingestion in OpenMetadata**
   - Observe the failure with "Invalid column name" errors for:
     - `relationships_un_rueckerstattungen_medis_base_PersonNr__PartnerNr__ref_un_person_base_`
     - `unique_un_abrechnungsposition_cur_dp_AbrechnungspositionHK`

## Expected Error Messages

When ingesting without the fix:
```
Failed to ingest CreateTestCaseRequest [relationships_un_rueckerstattungen_medis_base_PersonNr__PartnerNr__ref_un_person_base_] due to api request failure: Invalid column name PersonNr

Failed to ingest CreateTestCaseRequest [unique_un_abrechnungsposition_cur_dp_AbrechnungspositionHK] due to api request failure: Invalid column name dp_AbrechnungspositionHK
```

## Related Issues and PRs

- **Original Issue**: #23891 (fixed for Snowflake)
- **PR #23910**: "Fix #23891: dbt <> snowflake column case issue"
  - Modified: `TestCaseRepository.java` to use case-insensitive column validation (`Boolean.FALSE`)
  - Modified: `EntityRepository.java` to support optional case-sensitivity parameter

## Root Cause

The issue appears to be related to column name case sensitivity. Unity Catalog may preserve column name casing differently than Snowflake, causing validation failures even though the columns exist in the table.

## Next Steps

1. Verify the fix from PR #23910 is properly applied to Unity Catalog code paths
2. Check if Unity Catalog requires additional case-insensitive handling
3. Examine the dbt test parsing to ensure column names are extracted correctly
4. Review the relationship test entity link generation for proper table/column references

