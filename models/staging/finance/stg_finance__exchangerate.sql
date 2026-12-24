-- D365 Finance daily exchange rates (imported from the ECB). Grain: one row per currency pair per business day.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'exchangerate') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.validfrom as date) as rate_date,
    try_cast(src.fromcurrencycode as varchar(3)) as from_currency,
    try_cast(src.tocurrencycode as varchar(3)) as to_currency,
    try_cast(src.exchangeratetype as varchar(20)) as rate_type,
    try_cast(src.rate as decimal(18,6)) as rate,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
