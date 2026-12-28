-- fct_leads
-- Grain: one row per D365 CRM lead (an enquiry). Top of the recruitment funnel.
-- A lead that is "Qualified" became an application (opportunity) in CRM.
with leads as (
    select lead_id, contact_id, created_date, lead_source, campaign_id,
           programme_interest_name, campus_interest_name, intake_code,
           lead_state, qualifying_opportunity_id
    from {{ ref('stg_crm__lead') }}
),

-- a contact who later enrolled is keyed by student ID in dim_student, otherwise by contact ID
student_ids as (
    select contact_id, student_id
    from {{ ref('int_student_identity') }}
    where contact_id is not null
),

programmes as (
    select programme_code, programme_name from {{ ref('stg_crm__ub_programme') }}
),

campuses as (
    select campus_code, campus_name from {{ ref('stg_finance__legalentity_campus') }}
)

select
    l.lead_id,
    coalesce(s.student_id, l.contact_id)                            as student_key,
    cast(convert(char(8), l.created_date, 112) as int)              as created_date_key,
    l.created_date,
    coalesce(l.campaign_id, 'NONE')                                 as campaign_key,
    l.lead_source,
    p.programme_code                                                as programme_key,
    c.campus_code                                                   as campus_key,
    l.intake_code                                                   as intake_key,
    l.lead_state,
    case when l.lead_state = 'Qualified' then 1 else 0 end          as is_qualified,
    l.qualifying_opportunity_id                                     as application_id
from leads as l
left join student_ids as s
    on l.contact_id = s.contact_id
left join programmes as p
    on l.programme_interest_name = p.programme_name
left join campuses as c
    on l.campus_interest_name = c.campus_name
