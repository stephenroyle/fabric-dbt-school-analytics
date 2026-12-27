-- int_fx_monthly
-- One row per currency per month: the monthly AVERAGE rate (used for invoices and payments,
-- the same rate D365 Finance uses when it posts CHF to the ledger) and the month-end CLOSING
-- rate (used for balances still owed at month end). EUR rows are added with rate 1.
with rates as (
    select
        from_currency                                       as currency_code,
        datefromparts(year(rate_date), month(rate_date), 1) as month_start,
        rate_date,
        rate
    from {{ ref('stg_finance__exchangerate') }}
    where to_currency = 'EUR'
),

monthly as (
    select
        currency_code,
        month_start,
        cast(avg(cast(rate as decimal(28, 12))) as decimal(28, 12)) as avg_rate,
        max(rate_date)                    as last_rate_date
    from rates
    group by currency_code, month_start
),

with_closing as (
    select
        m.currency_code,
        m.month_start,
        m.avg_rate,
        r.rate as closing_rate
    from monthly as m
    inner join rates as r
        on m.currency_code = r.currency_code
        and m.last_rate_date = r.rate_date
)

select currency_code, month_start, avg_rate, closing_rate
from with_closing

union all

-- EUR needs no conversion, but a row per month keeps every join simple
select distinct 'EUR', month_start, cast(1 as decimal(18, 8)), cast(1 as decimal(18, 6))
from with_closing
