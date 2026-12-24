-- D365 Finance invoice lines. Grain: one row per invoice line.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'custinvoicetrans') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.invoiceid as varchar(20)) as invoice_id,
    try_cast(src.linenum as int) as line_number,
    try_cast(src.itemid as varchar(20)) as item_id,
    cast(src.name as varchar(200)) as line_description,
    try_cast(src.lineamount as decimal(18,2)) as line_amount,
    try_cast(src.currencycode as varchar(3)) as currency_code,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    cast(src.defaultdimensiondisplay as varchar(200)) as financial_dimensions,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
