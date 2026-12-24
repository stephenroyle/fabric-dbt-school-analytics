-- D365 Finance general ledger, summarised per month. Grain: one row per legal entity, account, cost centre and month.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'generaljournalaccountentry') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.journalnumber as varchar(20)) as journal_number,
    try_cast(src.accountingdate as date) as accounting_date,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(src.mainaccount as varchar(10)) as main_account,
    try_cast(src.costcenter as varchar(10)) as cost_centre_code,
    try_cast(src.transactioncurrencycode as varchar(3)) as transaction_currency_code,
    try_cast(src.transactioncurrencyamount as decimal(18,2)) as transaction_amount,
    try_cast(src.accountingcurrencyamount_eur as decimal(18,2)) as amount_eur,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
