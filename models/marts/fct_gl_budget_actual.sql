-- fct_gl_budget_actual
-- Grain: one row per main account x cost centre x legal entity x month.
-- Ledger actuals and budget side by side. Amounts use REPORT signs (revenue and costs both
-- positive) via dim_account.reporting_sign, so variance = actual - budget reads naturally.
-- Statistical account 900100 (intake targets, a quantity) is excluded here.
with actuals as (
    select
        main_account,
        cost_centre_code,
        legal_entity,
        eomonth(accounting_date) as month_end,
        sum(amount_eur)          as amount_eur
    from {{ ref('stg_finance__generaljournalaccountentry') }}
    group by main_account, cost_centre_code, legal_entity, eomonth(accounting_date)
),

budget as (
    select
        main_account,
        cost_centre_code,
        legal_entity,
        eomonth(budget_month) as month_end,
        sum(amount_eur)       as amount_eur
    from {{ ref('stg_finance__budgettransactionline') }}
    where budget_type <> 'Statistical'
    group by main_account, cost_centre_code, legal_entity, eomonth(budget_month)
),

combined as (
    select
        coalesce(a.main_account, b.main_account)         as main_account,
        coalesce(a.cost_centre_code, b.cost_centre_code) as cost_centre_code,
        coalesce(a.legal_entity, b.legal_entity)         as legal_entity,
        coalesce(a.month_end, b.month_end)               as month_end,
        a.amount_eur                                     as actual_ledger_eur,
        b.amount_eur                                     as budget_ledger_eur
    from actuals as a
    full outer join budget as b
        on a.main_account = b.main_account
        and a.cost_centre_code = b.cost_centre_code
        and a.legal_entity = b.legal_entity
        and a.month_end = b.month_end
),

accounts as (
    select account_key, reporting_sign
    from {{ ref('dim_account') }}
)

select
    c.main_account                                                  as account_key,
    c.cost_centre_code                                              as cost_centre_key,
    c.legal_entity,
    cast(convert(char(8), c.month_end, 112) as int)                 as month_date_key,
    c.month_end,
    c.actual_ledger_eur,
    c.budget_ledger_eur,
    c.actual_ledger_eur * acc.reporting_sign                        as actual_eur,
    c.budget_ledger_eur * acc.reporting_sign                        as budget_eur
from combined as c
inner join accounts as acc
    on c.main_account = acc.account_key
