-- fct_receivables_snapshot
-- Grain: one row per OPEN invoice per month end (periodic snapshot).
-- "Open" = invoice amount minus everything settled against it up to that month end.
-- Balances are converted at the month-end CLOSING rate (standard for amounts still owed).
with invoices as (
    select customer_trans_recid, invoice_id, customer_account, transaction_date as invoice_date,
           due_date, amount as invoice_amount, currency_code, legal_entity
    from {{ ref('stg_finance__custtrans') }}
    where transaction_type = 'Invoice'
),

settlements as (
    select invoice_trans_recid, settlement_date, settled_amount
    from {{ ref('stg_finance__custsettlement') }}
),

month_ends as (
    select date_day as month_end
    from {{ ref('dim_date') }}
    where date_day = month_end
      and date_day <= cast('{{ var("actuals_end") }}' as date)
),

-- every invoice paired with every month end from its invoice month onwards
invoice_months as (
    select i.*, m.month_end
    from invoices as i
    inner join month_ends as m
        on m.month_end >= i.invoice_date
),

balances as (
    select
        im.customer_trans_recid,
        im.invoice_id,
        im.customer_account,
        im.invoice_date,
        im.due_date,
        im.currency_code,
        im.legal_entity,
        im.month_end,
        im.invoice_amount - coalesce(sum(s.settled_amount), 0) as open_amount_local
    from invoice_months as im
    left join settlements as s
        on im.customer_trans_recid = s.invoice_trans_recid
        and s.settlement_date <= im.month_end
    group by im.customer_trans_recid, im.invoice_id, im.customer_account, im.invoice_date,
             im.due_date, im.currency_code, im.legal_entity, im.month_end, im.invoice_amount
),

student_ids as (
    select student_id, customer_account
    from {{ ref('int_student_identity') }}
),

fx as (
    select currency_code, month_start, closing_rate
    from {{ ref('int_fx_monthly') }}
)

select
    b.invoice_id,
    cast(convert(char(8), b.month_end, 112) as int)                 as snapshot_date_key,
    b.month_end                                                     as snapshot_date,
    i.student_id                                                    as student_key,
    b.customer_account,
    b.legal_entity,
    b.invoice_date,
    b.due_date,
    datediff(day, b.due_date, b.month_end)                          as days_past_due,
    case
        when datediff(day, b.due_date, b.month_end) <= 0  then '0 Not yet due'
        when datediff(day, b.due_date, b.month_end) <= 30 then '1-30 days'
        when datediff(day, b.due_date, b.month_end) <= 60 then '31-60 days'
        when datediff(day, b.due_date, b.month_end) <= 90 then '61-90 days'
        else '90+ days'
    end                                                             as ageing_bucket,
    b.currency_code,
    b.open_amount_local,
    fx.closing_rate                                                 as fx_rate,
    cast(b.open_amount_local * fx.closing_rate as decimal(18, 6))   as open_amount_eur
from balances as b
left join student_ids as i
    on b.customer_account = i.customer_account
left join fx
    on b.currency_code = fx.currency_code
    and fx.month_start = datefromparts(year(b.month_end), month(b.month_end), 1)
where b.open_amount_local > 0.005
