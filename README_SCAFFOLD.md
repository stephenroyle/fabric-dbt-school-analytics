# dbt scaffold (written by Claude, 24 Dec)

Copy these folders into the `fabric-dbt-school-analytics` repo. They cover the repetitive parts only.

| Path | What | Who |
| --- | --- | --- |
| `dbt_project.yml` | project config + reporting-window vars | scaffold |
| `macros/not_deleted.sql` | drops Fabric Link soft-deleted rows | scaffold |
| `macros/choice_label.sql` | decodes Dataverse choice codes via optionsetmetadata | scaffold |
| `models/staging/sources.yml` | 20 D365 source tables in the Lakehouse | scaffold |
| `models/staging/crm|finance/stg_*.sql` | 19 staging models: rename, cast, decode, filter | scaffold |
| `models/staging/*/_*__models.yml` | descriptions with grain + PK tests | scaffold |
| `models/marts/dim_date.sql`, `dim_intake.sql`, `dim_cost_centre.sql` | generated dimensions | scaffold |
| `dim_student`, `dim_programme`, `dim_campus`, `dim_channel`, `dim_account` | identity match + reference dims | **Stephen** |
| all 10 facts, incl. `fct_applications`, `fct_receivables_snapshot` | the interview story | **Stephen** |
| ledger reconciliation test | billed tuition = GL 400100+400200 | **Stephen** |

Set `raw_lakehouse` in dbt_project.yml to the Lakehouse name you create.
## How far it's tested (24 Dec)
- `dbt parse` and `dbt compile` pass with dbt-fabric 1.12 (22 models, 30 tests, 20 sources).
- The compiled SQL was run against all 20 CSVs in a local test database: every model builds, row counts match the raw files, every choice code decodes, all 30 tests pass, and every remaining NULL is a genuine blank in the source.
- Not yet run on Fabric itself: if the first `dbt build` fails, it will be a connection or naming detail, not the SQL logic.

## Fabric rules to remember in your own models
- Text comparisons are **case-sensitive** (Fabric's default collation). Match emails with `lower(email)`, or the planted upper-case duplicates won't match.
- A stored `datetime2` needs a precision of 0–6, e.g. `cast(x as datetime2(6))`.
- No recursive CTEs, no `GROUP BY 1`, no `JOIN ... USING`; integer ÷ integer truncates (use `* 1.0`).
- Convert CHF at the **monthly average** rate of the invoice month: that's what the ledger used, so the reconciliation test ties.
- `dim_student` is every person (all CRM contacts + pre-CRM students), not only students, so every lead has a row.
