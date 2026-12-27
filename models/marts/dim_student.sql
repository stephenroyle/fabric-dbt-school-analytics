-- dim_student
-- One row per PERSON across D365 CRM and student records:
--   * every enrolled student (from the key map, with their CRM and Finance IDs), plus
--   * every CRM contact who never became a student (enquirers), so the funnel can use it too.
-- student_key = student ID for students, CRM contact ID for enquirers.
with student_ids as (
    select student_id, contact_id, contact_match, customer_account, customer_match
    from {{ ref('int_student_identity') }}
),

students as (
    select student_id, first_name, last_name, nationality_region, funding_type,
           programme_code, major, campus_code, intake_code
    from {{ ref('stg_crm__ub_student') }}
),

contacts as (
    select contact_id, first_name, last_name, nationality_region, created_date
    from {{ ref('stg_crm__contact') }}
),

enrolled as (
    select
        i.student_id                                        as student_key,
        i.student_id,
        i.contact_id,
        i.customer_account,
        -- student records hold surnames in capitals: show "Ivan Silva", not "Ivan SILVA"
        concat(s.first_name, ' ', upper(left(s.last_name, 1)), lower(substring(s.last_name, 2, 200))) as full_name,
        s.nationality_region,
        s.funding_type,
        s.programme_code,
        s.major,
        s.campus_code,
        s.intake_code,
        1                                                   as is_student,
        i.contact_match,
        i.customer_match
    from student_ids as i
    inner join students as s
        on i.student_id = s.student_id
),

enquirers as (
    select
        c.contact_id                                        as student_key,
        cast(null as varchar(10))                           as student_id,
        c.contact_id,
        cast(null as varchar(20))                           as customer_account,
        concat(c.first_name, ' ', c.last_name)                    as full_name,
        c.nationality_region,
        cast(null as varchar(200))                          as funding_type,
        cast(null as varchar(5))                            as programme_code,
        cast(null as varchar(200))                          as major,
        cast(null as varchar(5))                            as campus_code,
        cast(null as varchar(7))                            as intake_code,
        0                                                   as is_student,
        cast(null as varchar(20))                           as contact_match,
        cast(null as varchar(20))                           as customer_match
    from contacts as c
    where c.contact_id not in (
        select contact_id from student_ids where contact_id is not null
    )
)

select * from enrolled
union all
select * from enquirers
