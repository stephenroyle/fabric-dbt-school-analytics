-- int_student_identity
-- One row per student, with that person's key in every system:
--   student_id (student records), contact_id (D365 CRM), customer_account (D365 Finance).
-- Facts carry only their own system's key, so they use this to find the student.
-- Rules, strongest first. Name is only tried on records no stronger rule has claimed.

with students as (
    select student_id, first_name, last_name, email, campus_code
    from {{ ref('stg_crm__ub_student') }}
),

contacts as (
    select contact_id, student_id, customer_account, email
    from {{ ref('stg_crm__contact') }}
),

custtable as (
    select
        customer_account,
        student_id,
        legal_entity,
        -- "Rossi, Omar" -> "omar rossi"; "Omar Rossi" -> "omar rossi"
        lower(trim(
            case when customer_name like '%,%'
                 then concat(trim(substring(customer_name, charindex(',', customer_name) + 1, 200)),
                             ' ', left(customer_name, charindex(',', customer_name) - 1))
                 else customer_name
            end
        )) as name_key
    from {{ ref('stg_finance__custtable') }}
),

legal_entities as (
    select legal_entity, campus_code
    from {{ ref('stg_finance__legalentity_campus') }}
),

-- CRM: student ID first, else email
student_contacts as (
    select
        s.student_id,
        coalesce(c.contact_id, c2.contact_id) as contact_id,
        case
            when c.contact_id  is not null then 'student_id'
            when c2.contact_id is not null then 'email'
        end as contact_match
    from students as s
    left join contacts as c
        on s.student_id = c.student_id
    left join contacts as c2
        on lower(s.email) = lower(c2.email)
        and c.contact_id is null
),

-- Finance: student ID first, else the account number held on the CRM contact
finance_strong as (
    select
        sc.student_id,
        coalesce(f1.customer_account, f2.customer_account) as customer_account,
        case
            when f1.customer_account is not null then 'student_id'
            when f2.customer_account is not null then 'crm_account'
        end as customer_match
    from student_contacts as sc
    left join contacts as c
        on sc.contact_id = c.contact_id
    left join custtable as f1
        on sc.student_id = f1.student_id
    left join custtable as f2
        on c.customer_account = f2.customer_account
        and f1.customer_account is null
),

-- Finance customers that no strong rule has claimed
unclaimed_customers as (
    select ct.customer_account, ct.name_key, ct.legal_entity
    from custtable as ct
    where ct.student_id is null
      and ct.customer_account not in (
          select customer_account from finance_strong where customer_account is not null
      )
),

-- Last resort: same name AND same campus, among unclaimed records only
student_customers as (
    select
        fs.student_id,
        coalesce(fs.customer_account, u.customer_account) as customer_account,
        coalesce(fs.customer_match, case when u.customer_account is not null then 'name_campus' end) as customer_match
    from finance_strong as fs
    inner join students as s
        on fs.student_id = s.student_id
    left join legal_entities as le
        on s.campus_code = le.campus_code
    left join unclaimed_customers as u
        on lower(trim(concat(s.first_name, ' ', s.last_name))) = u.name_key
        and le.legal_entity = u.legal_entity
        and fs.customer_account is null
)

select
    sc.student_id,
    sc.contact_id,
    sc.contact_match,
    cu.customer_account,
    cu.customer_match
from student_contacts as sc
inner join student_customers as cu
    on sc.student_id = cu.student_id
