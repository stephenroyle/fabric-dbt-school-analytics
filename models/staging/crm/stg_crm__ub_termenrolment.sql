-- Student status per term (custom D365 CRM table). Grain: one row per student per term.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'ub_termenrolment') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.ub_enrolmentid as varchar(20)) as enrolment_id,
    try_cast(src.ub_studentid as varchar(10)) as student_id,
    try_cast(src.ub_termcode as varchar(12)) as term_code,
    try_cast(src.ub_termstartdate as date) as term_start_date,
    try_cast(src.ub_termnumber as int) as term_number,
    try_cast(src.ub_programmecode as varchar(5)) as programme_code,
    try_cast(src.ub_campuscode as varchar(5)) as campus_code,
    {{ choice_label('ub_termenrolment', 'ub_status', 'src.ub_status') }} as enrolment_status,
    try_cast(src.ub_withdrawaldate as date) as withdrawal_date,
    {{ choice_label('ub_termenrolment', 'ub_withdrawalreason', 'src.ub_withdrawalreason') }} as withdrawal_reason,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
