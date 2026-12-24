-- Legal entities and the campuses they run. Grain: one row per campus.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'legalentity_campus') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(src.campus_code as varchar(5)) as campus_code,
    cast(src.campus_name as varchar(200)) as campus_name,
    try_cast(src.country as varchar(2)) as country_code,
    try_cast(src.currency as varchar(3)) as currency_code,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
