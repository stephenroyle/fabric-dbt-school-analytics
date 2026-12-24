-- D365 CRM leads (enquiries). Grain: one row per lead.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'lead') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.leadid as varchar(36)) as lead_id,
    try_cast(src.contactid as varchar(36)) as contact_id,
    try_cast(src.createdon as date) as created_date,
    {{ choice_label('lead', 'leadsourcecode', 'src.leadsourcecode') }} as lead_source,
    try_cast(src.campaignid as varchar(36)) as campaign_id,
    cast(src.ub_programmeinterest as varchar(200)) as programme_interest_name,
    cast(src.ub_campusinterest as varchar(200)) as campus_interest_name,
    try_cast(src.ub_intakeinterest as varchar(7)) as intake_code,
    cast(src.emailaddress1 as varchar(200)) as email,
    {{ choice_label('lead', 'statecode', 'src.statecode') }} as lead_state,
    try_cast(src.qualifyingopportunityid as varchar(36)) as qualifying_opportunity_id,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
