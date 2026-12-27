-- Revenue reconciles to the ledger to the cent.
-- For every legal entity and month in the reporting window, the invoice lines (tuition minus
-- scholarships, in EUR) must equal what D365 posted to GL accounts 400100 + 400200.
-- Returns the months that DON'T match; the test passes when it returns nothing.
with invoiced as (
    select
        legal_entity,
        eomonth(invoice_date)  as month_end,
        sum(line_amount_eur)   as invoiced_eur
    from {{ ref('fct_invoice_lines') }}
    group by legal_entity, eomonth(invoice_date)
),

ledger as (
    select
        legal_entity,
        eomonth(accounting_date) as month_end,
        -sum(amount_eur)         as ledger_eur      -- revenue is a credit (negative) in the GL
    from {{ ref('stg_finance__generaljournalaccountentry') }}
    where main_account in ('400100', '400200')
    group by legal_entity, eomonth(accounting_date)
)

select
    coalesce(i.legal_entity, l.legal_entity) as legal_entity,
    coalesce(i.month_end, l.month_end)       as month_end,
    i.invoiced_eur,
    l.ledger_eur,
    coalesce(i.invoiced_eur, 0) - coalesce(l.ledger_eur, 0) as difference_eur
from invoiced as i
full outer join ledger as l
    on i.legal_entity = l.legal_entity
    and i.month_end = l.month_end
where coalesce(i.month_end, l.month_end)
      between cast('{{ var("report_start") }}' as date) and cast('{{ var("actuals_end") }}' as date)
  and abs(coalesce(i.invoiced_eur, 0) - coalesce(l.ledger_eur, 0)) > 0.01
