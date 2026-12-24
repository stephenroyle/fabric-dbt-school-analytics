-- Student records (custom D365 CRM table). Grain: one row per student.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'ub_student') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.ub_studentid as varchar(10)) as student_id,
    cast(src.ub_firstname as varchar(200)) as first_name,
    cast(src.ub_lastname as varchar(200)) as last_name,
    cast(src.ub_email as varchar(200)) as email,
    try_cast(src.ub_dateofbirth as date) as birth_date,
    cast(src.ub_nationalityregion as varchar(200)) as nationality_region,
    try_cast(src.ub_programmecode as varchar(5)) as programme_code,
    cast(src.ub_major as varchar(200)) as major,
    try_cast(src.ub_campuscode as varchar(5)) as campus_code,
    try_cast(src.ub_intakecode as varchar(7)) as intake_code,
    {{ choice_label('ub_student', 'ub_fundingtype', 'src.ub_fundingtype') }} as funding_type,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
