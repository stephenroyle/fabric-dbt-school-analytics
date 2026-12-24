-- D365 Finance customer transactions (invoices +, payments -). Grain: one row per customer transaction.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'custtrans') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.recid as bigint) as customer_trans_recid,
    try_cast(src.voucher as varchar(20)) as voucher,
    try_cast(src.accountnum as varchar(20)) as customer_account,
    try_cast(src.transdate as date) as transaction_date,
    try_cast(src.transtype as varchar(10)) as transaction_type,
    try_cast(src.invoice as varchar(20)) as invoice_id,
    try_cast(src.amountcur as decimal(18,2)) as amount,
    try_cast(src.currencycode as varchar(3)) as currency_code,
    try_cast(src.duedate as date) as due_date,
    try_cast(src.paymmode as varchar(10)) as payment_method,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
