-- dim_campus: one row per campus, with the D365 Finance legal entity that bills it.
-- Barcelona and Online share legal entity UBES.
select
    campus_code      as campus_key,
    campus_code,
    campus_name,
    country_code,
    legal_entity,
    currency_code
from {{ ref('stg_finance__legalentity_campus') }}
