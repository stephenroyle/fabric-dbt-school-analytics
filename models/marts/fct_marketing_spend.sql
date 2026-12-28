-- fct_marketing_spend
-- Grain: one row per D365 CRM campaign activity (an ad flight, fair, agent fee...) with its actual cost.
-- Pairs with fct_leads for cost per lead / cost per enrolment by campaign and channel.
select
    activity_id,
    coalesce(campaign_id, 'NONE')                                   as campaign_key,
    cast(convert(char(8), start_date, 112) as int)                  as activity_date_key,
    start_date                                                      as activity_date,
    subject,
    actual_cost_eur
from {{ ref('stg_crm__campaignactivity') }}
