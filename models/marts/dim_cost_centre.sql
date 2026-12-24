-- One row per cost centre. D365 Finance holds these as a financial dimension; we derive the list from ledger and budget.
with codes as (
    select cost_centre_code from {{ ref('stg_finance__generaljournalaccountentry') }}
    union
    select cost_centre_code from {{ ref('stg_finance__budgettransactionline') }}
)

select
    cost_centre_code as cost_centre_key,
    cost_centre_code,
    case cost_centre_code
        when 'ACAD'  then 'Academic'
        when 'ADMIN' then 'Administration'
        when 'MKT'   then 'Marketing & admissions'
        when 'OPS'   then 'Operations & facilities'
        when 'IT'    then 'IT'
        else cost_centre_code
    end as cost_centre_name
from codes
where cost_centre_code is not null
