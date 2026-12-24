-- D365 CRM marketing campaigns. Grain: one row per campaign.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'campaign') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.campaignid as varchar(36)) as campaign_id,
    cast(src.name as varchar(200)) as campaign_name,
    {{ choice_label('campaign', 'ub_channel', 'src.ub_channel') }} as channel,
    try_cast(src.ub_targetintake as varchar(7)) as intake_code,
    try_cast(src.actualstart as date) as start_date,
    try_cast(src.actualend as date) as end_date,
    try_cast(src.budgetedcost as decimal(18,2)) as budgeted_cost_eur,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
