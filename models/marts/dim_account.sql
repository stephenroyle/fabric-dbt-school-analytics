-- dim_account: one row per D365 Finance main account (chart of accounts).
-- reporting_sign turns ledger signs (revenue is a credit, so negative) into report signs
-- (revenue and costs both shown as positive numbers).
select
    main_account     as account_key,
    main_account,
    account_name,
    account_type,
    account_group,
    case when account_type = 'Revenue' then -1 else 1 end as reporting_sign
from {{ ref('stg_finance__mainaccount') }}
where account_type <> 'Statistical'
