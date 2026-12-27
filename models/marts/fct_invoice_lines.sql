-- fct_invoice_lines
-- Grain: one row per D365 Finance invoice line (tuition charge or scholarship discount).
-- CHF lines are converted at the MONTHLY AVERAGE rate, the same rate the ledger uses,
-- so this fact reconciles to GL accounts 400100 + 400200 to the cent (see tests/).
with lines as (
    select invoice_id, line_number, item_id, line_description, line_amount, currency_code,
           legal_entity, financial_dimensions
    from {{ ref('stg_finance__custinvoicetrans') }}
),

headers as (
    select invoice_id, customer_account, invoice_date, due_date
    from {{ ref('stg_finance__custinvoicejour') }}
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
    l.invoice_id,
    l.line_number,
    i.student_id                                                    as student_key,
    h.customer_account,
    cast(convert(char(8), h.invoice_date, 112) as int)              as invoice_date_key,
    cast(convert(char(8), h.due_date, 112) as int)                  as due_date_key,
    h.invoice_date,
    h.due_date,
    -- financial dimensions arrive as one text field: "PRG-BBA|CMP-BCN|INT-2024-10"
    substring(l.financial_dimensions, 5, charindex('|', l.financial_dimensions) - 5)  as programme_key,
    substring(l.financial_dimensions, charindex('CMP-', l.financial_dimensions) + 4, 3) as campus_key,
    right(l.financial_dimensions, 7)                                as intake_key,
    l.legal_entity,
    l.item_id                                                       as line_type,
    l.line_description,
    l.currency_code,
    l.line_amount                                                   as line_amount_local,
    fx.avg_rate                                                     as fx_rate,
    cast(l.line_amount * fx.avg_rate as decimal(18, 6))             as line_amount_eur
from lines as l
inner join headers as h
    on l.invoice_id = h.invoice_id
left join student_ids as i
    on h.customer_account = i.customer_account
left join fx
    on l.currency_code = fx.currency_code
    and fx.month_start = datefromparts(year(h.invoice_date), month(h.invoice_date), 1)
