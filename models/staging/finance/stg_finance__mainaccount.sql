-- D365 Finance chart of accounts. Grain: one row per account.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'mainaccount') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.mainaccountid as varchar(10)) as main_account,
    cast(src.name as varchar(200)) as account_name,
    cast(src.type as varchar(200)) as account_type,
    cast(src.ub_accountgroup as varchar(200)) as account_group,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
