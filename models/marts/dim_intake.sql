-- One row per intake (October and February starts). Built from the intake codes in student records.
with intakes as (
    select distinct intake_code from {{ ref('stg_crm__ub_student') }}
)

select
    intake_code                                                   as intake_key,
    intake_code,
    cast(left(intake_code, 4) as int)                             as intake_year,
    case when right(intake_code, 2) = '10' then 'October' else 'February' end as intake_season,
    case when right(intake_code, 2) = '10'
         then concat(left(intake_code, 4), '/', right(cast(left(intake_code, 4) as int) + 1, 2))
         else concat(cast(left(intake_code, 4) as int) - 1, '/', right(left(intake_code, 4), 2))
    end                                                           as academic_year,
    case when intake_code >= '2024-10' then 1 else 0 end          as is_crm_era
from intakes
