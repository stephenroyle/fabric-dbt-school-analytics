-- Programme reference list. Grain: one row per programme.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'ub_programme') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.ub_programmecode as varchar(5)) as programme_code,
    cast(src.ub_crmprogrammename as varchar(200)) as programme_name,
    cast(src.ub_level as varchar(200)) as programme_level,
    try_cast(src.ub_terms as int) as terms,
    try_cast(src.ub_annualfeeeur as decimal(18,2)) as annual_fee_eur,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
