-- dim_programme: one row per programme (BBA, MSc, MBA).
select
    programme_code   as programme_key,
    programme_code,
    programme_name,
    programme_level,
    terms,
    annual_fee_eur
from {{ ref('stg_crm__ub_programme') }}
