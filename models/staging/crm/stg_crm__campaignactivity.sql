-- D365 CRM campaign activities carrying monthly campaign cost. Grain: one row per campaign per month.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'campaignactivity') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.activityid as varchar(36)) as activity_id,
    try_cast(src.regardingobjectid as varchar(36)) as campaign_id,
    cast(src.subject as varchar(200)) as subject,
    try_cast(src.channeltypecode as int) as channel_type_code,
    try_cast(src.scheduledstart as date) as start_date,
    try_cast(src.scheduledend as date) as end_date,
    try_cast(src.actualcost as decimal(18,2)) as actual_cost_eur,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
