-- D365 Finance budget lines; statistical account 900100 holds intake targets. Grain: one row per budget line.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'budgettransactionline') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.budgetmodel as varchar(10)) as budget_model,
    try_cast(src.date as date) as budget_month,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(src.mainaccount as varchar(10)) as main_account,
    try_cast(src.costcenter as varchar(10)) as cost_centre_code,
    cast(src.budgettype as varchar(200)) as budget_type,
    try_cast(src.amount_eur as decimal(18,2)) as amount_eur,
    try_cast(src.quantity as int) as quantity,
    cast(src.defaultdimensiondisplay as varchar(200)) as financial_dimensions,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
