-- fct_term_enrolments
-- Grain: one row per student per term (student records). Drives enrolment counts and retention.
-- Retention = of students in a term that has a "next term" already started,
-- how many enrolled in it (continued_next_term).
with terms as (
    select enrolment_id, student_id, term_code, term_start_date, term_number,
           programme_code, campus_code, enrolment_status, withdrawal_date, withdrawal_reason
    from {{ ref('stg_crm__ub_termenrolment') }}
),

students as (
    select student_id, intake_code from {{ ref('stg_crm__ub_student') }}
),

programmes as (
    select programme_code, terms from {{ ref('stg_crm__ub_programme') }}
),

-- latest term start in the data = the current term; a next term after it hasn't happened yet
current_term as (
    select max(term_start_date) as current_term_start from terms
)

select
    t.enrolment_id,
    t.student_id                                                    as student_key,
    t.term_code,
    t.term_number,
    cast(convert(char(8), t.term_start_date, 112) as int)           as term_start_date_key,
    t.term_start_date,
    t.programme_code                                                as programme_key,
    t.campus_code                                                   as campus_key,
    s.intake_code                                                   as intake_key,
    t.enrolment_status,
    case when t.enrolment_status = 'Withdrawn' then 1 else 0 end    as is_withdrawn,
    cast(convert(char(8), t.withdrawal_date, 112) as int)           as withdrawal_date_key,
    t.withdrawal_reason,
    case when t.term_number = p.terms then 1 else 0 end             as is_final_term,
    -- eligible for the retention rate: not the final term, and the next term has started
    case when t.term_number < p.terms
          and t.term_start_date < ct.current_term_start then 1 else 0 end as is_retention_eligible,
    case when exists (
            select 1 from terms as n
            where n.student_id = t.student_id
              and n.term_number = t.term_number + 1
         ) then 1 else 0 end                                        as continued_next_term
from terms as t
left join students as s
    on t.student_id = s.student_id
left join programmes as p
    on t.programme_code = p.programme_code
cross join current_term as ct
