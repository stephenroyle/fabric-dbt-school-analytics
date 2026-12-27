-- fct_payments
-- Grain: one row per payment received (D365 Finance customer transaction of type Payment).
-- D365 stores payments as negative amounts on the customer account; shown here as positive.
with payments as (
    select customer_trans_recid, voucher, customer_account, transaction_date, amount,
           currency_code, payment_method, legal_entity
    from {{ ref('stg_finance__custtrans') }}
    where transaction_type = 'Payment'
),

student_ids as (
    select student_id, customer_account
    from {{ ref('int_student_identity') }}
),

fx as (
    select currency_code, month_start, avg_rate
    from {{ ref('int_fx_monthly') }}
)

select
    p.customer_trans_recid                                          as payment_id,
    p.voucher,
    i.student_id                                                    as student_key,
    p.customer_account,
    cast(convert(char(8), p.transaction_date, 112) as int)          as payment_date_key,
    p.transaction_date                                              as payment_date,
    p.legal_entity,
    p.payment_method,
    p.currency_code,
    -p.amount                                                       as payment_amount_local,
    fx.avg_rate                                                     as fx_rate,
    cast(-p.amount * fx.avg_rate as decimal(18, 6))                 as payment_amount_eur
from payments as p
left join student_ids as i
    on p.customer_account = i.customer_account
left join fx
    on p.currency_code = fx.currency_code
    and fx.month_start = datefromparts(year(p.transaction_date), month(p.transaction_date), 1)
