-- D365 Finance invoice headers. Grain: one row per invoice.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'custinvoicejour') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.invoiceid as varchar(20)) as invoice_id,
    try_cast(src.invoiceaccount as varchar(20)) as customer_account,
    try_cast(src.invoicedate as date) as invoice_date,
    try_cast(src.duedate as date) as due_date,
    try_cast(src.currencycode as varchar(3)) as currency_code,
    try_cast(src.invoiceamount as decimal(18,2)) as invoice_amount,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    cast(src.defaultdimensiondisplay as varchar(200)) as financial_dimensions,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
