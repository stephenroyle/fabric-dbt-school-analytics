-- D365 Finance customers (students as customers). Grain: one row per customer.
-- Scaffolded: rename to snake_case, cast types, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('finance', 'custtable') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.accountnum as varchar(20)) as customer_account,
    cast(src.name as varchar(200)) as customer_name,
    try_cast(src.dataareaid as varchar(4)) as legal_entity,
    try_cast(src.custgroup as varchar(10)) as customer_group,
    try_cast(src.currency as varchar(3)) as currency_code,
    try_cast(src.ub_sisstudentid as varchar(10)) as student_id,
    try_cast(src.createddatetime as date) as created_date,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
