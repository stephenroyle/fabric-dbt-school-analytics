-- dim_legal_entity: one row per D365 Finance legal entity (the company that bills and books).
-- Payments, receivables and the ledger are booked by legal entity, not campus,
-- so this dim lets one slicer filter every finance fact. UBES runs Barcelona + Online.
select
    legal_entity                                        as legal_entity_key,
    legal_entity,
    max(country_code)                                   as country_code,
    max(currency_code)                                  as currency_code,
    string_agg(campus_name, ' + ')
        within group (order by campus_name)             as campuses
from {{ ref('stg_finance__legalentity_campus') }}
group by legal_entity
