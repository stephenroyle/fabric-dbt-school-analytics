-- D365 CRM opportunities, used as applications. Grain: one row per application.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'opportunity') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.opportunityid as varchar(36)) as opportunity_id,
    try_cast(src.parentcontactid as varchar(36)) as contact_id,
    try_cast(src.originatingleadid as varchar(36)) as lead_id,
    cast(src.ub_programme as varchar(200)) as programme_name,
    cast(src.ub_major as varchar(200)) as major,
    cast(src.ub_campus as varchar(200)) as campus_name,
    try_cast(src.ub_intake as varchar(7)) as intake_code,
    {{ choice_label('opportunity', 'ub_fundingtype', 'src.ub_fundingtype') }} as funding_type,
    try_cast(src.ub_scholarshippct as int) as scholarship_pct,
    try_cast(src.createdon as date) as started_date,
    try_cast(src.ub_submittedon as date) as submitted_date,
    try_cast(src.ub_decisionon as date) as decision_date,
    {{ choice_label('opportunity', 'ub_decision', 'src.ub_decision') }} as decision,
    try_cast(src.ub_depositpaidon as date) as deposit_paid_date,
    try_cast(src.ub_enrolledon as date) as enrolled_date,
    {{ choice_label('opportunity', 'statuscode', 'src.statuscode') }} as application_status,
    try_cast(src.ub_sisstudentid as varchar(10)) as student_id,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
