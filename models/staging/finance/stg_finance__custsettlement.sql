-- D365 Finance settlements linking payments to invoices. Grain: one row per settlement.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'custsettlement') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.recid as bigint) as settlement_recid,
    try_cast(src.transrecid as bigint) as invoice_trans_recid,
    try_cast(src.offsetrecid as bigint) as payment_trans_recid,
    try_cast(src.accountnum as varchar(20)) as customer_account,
    try_cast(src.transdate as date) as settlement_date,
    try_cast(src.settleamountcur as decimal(18,2)) as settled_amount,
    try_cast(src.currencycode as varchar(3)) as currency_code,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
