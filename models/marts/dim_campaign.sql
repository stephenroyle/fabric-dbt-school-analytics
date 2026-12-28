-- dim_campaign: one row per D365 CRM marketing campaign.
-- Plus one "(No campaign)" row, so leads without a campaign still join (direct/organic enquiries).
select
    campaign_id                                         as campaign_key,
    campaign_name,
    channel,
    intake_code                                         as target_intake_code,
    start_date,
    end_date,
    budgeted_cost_eur
from {{ ref('stg_crm__campaign') }}

union all

select
    'NONE', '(No campaign)', '(None)', null, null, null, null
