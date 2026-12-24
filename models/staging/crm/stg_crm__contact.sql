-- D365 CRM contacts (people). Grain: one row per contact.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'contact') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.contactid as varchar(36)) as contact_id,
    cast(src.firstname as varchar(200)) as first_name,
    cast(src.lastname as varchar(200)) as last_name,
    cast(src.emailaddress1 as varchar(200)) as email,
    try_cast(src.birthdate as date) as birth_date,
    try_cast(src.address1_country as varchar(2)) as country_code,
    {{ choice_label('contact', 'ub_nationalityregion', 'src.ub_nationalityregion') }} as nationality_region,
    try_cast(src.createdon as date) as created_date,
    try_cast(src.ub_sisstudentid as varchar(10)) as student_id,
    try_cast(src.ub_d365fo_custaccount as varchar(20)) as customer_account,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
