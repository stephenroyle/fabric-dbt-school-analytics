-- fct_applications
-- Grain: one row per application (D365 CRM opportunity). Accumulating snapshot:
-- one date per funnel milestone, filled in as the applicant moves through.
--   started -> submitted -> decision (admitted/rejected) -> deposit paid -> enrolled
with apps as (
    select opportunity_id, contact_id, lead_id, programme_name, campus_name, intake_code,
           funding_type, scholarship_pct, started_date, submitted_date, decision_date,
           decision, deposit_paid_date, enrolled_date, application_status, student_id
    from {{ ref('stg_crm__opportunity') }}
),

-- campaign and source come from the lead the application started as
leads as (
    select lead_id, campaign_id, lead_source from {{ ref('stg_crm__lead') }}
),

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
    a.opportunity_id                                                as application_id,
    a.lead_id,
    coalesce(a.student_id, s.student_id, a.contact_id)              as student_key,
    coalesce(ld.campaign_id, 'NONE')                                as campaign_key,
    ld.lead_source,
    p.programme_code                                                as programme_key,
    c.campus_code                                                   as campus_key,
    a.intake_code                                                   as intake_key,
    a.funding_type,
    a.scholarship_pct,
    a.application_status,
    a.decision,
    cast(convert(char(8), a.started_date, 112) as int)              as started_date_key,
    cast(convert(char(8), a.submitted_date, 112) as int)            as submitted_date_key,
    cast(convert(char(8), a.decision_date, 112) as int)             as decision_date_key,
    cast(convert(char(8), a.deposit_paid_date, 112) as int)         as deposit_paid_date_key,
    cast(convert(char(8), a.enrolled_date, 112) as int)             as enrolled_date_key,
    a.started_date,
    a.submitted_date,
    a.decision_date,
    a.deposit_paid_date,
    a.enrolled_date,
    -- milestone flags: sum them for funnel counts
    1                                                               as is_started,
    case when a.submitted_date is not null then 1 else 0 end        as is_submitted,
    case when a.decision = 'Admitted' then 1 else 0 end             as is_admitted,
    case when a.deposit_paid_date is not null then 1 else 0 end     as is_deposit_paid,
    case when a.enrolled_date is not null then 1 else 0 end         as is_enrolled,
    datediff(day, a.submitted_date, a.decision_date)                as days_submit_to_decision
from apps as a
left join leads as ld
    on a.lead_id = ld.lead_id
left join student_ids as s
    on a.contact_id = s.contact_id
left join programmes as p
    on a.programme_name = p.programme_name
left join campuses as c
    on a.campus_name = c.campus_name
