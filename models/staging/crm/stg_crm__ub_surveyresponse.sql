-- Annual student satisfaction survey responses. Grain: one row per response.
-- Scaffolded: rename to snake_case, cast types, decode choice codes to labels, drop rows Fabric Link marks as deleted.
with src as (
    select * from {{ source('crm', 'ub_surveyresponse') }}
    where {{ not_deleted('isdelete') }}
)

select
    try_cast(src.ub_responseid as varchar(10)) as response_id,
    try_cast(src.ub_studentid as varchar(10)) as student_id,
    cast(src.ub_surveyname as varchar(200)) as survey_name,
    try_cast(src.ub_academicyear as varchar(7)) as academic_year,
    try_cast(src.ub_responsedate as date) as response_date,
    try_cast(src.ub_q1overallsatisfaction as int) as q1_overall_satisfaction,
    try_cast(src.ub_q2teachingquality as int) as q2_teaching_quality,
    try_cast(src.ub_q3wouldrecommend as int) as q3_would_recommend,
    try_cast(replace(replace(src.sinkmodifiedon, 'T', ' '), 'Z', '') as datetime2(0)) as source_modified_at
from src
