-- One row per day across ALL data history (var data_start → report_end), so every fact date
-- finds its row. Charts filter on is_reporting_window (Sep 2024 – Aug 2027, locked 24 Dec).
-- Fiscal year runs Sep–Aug and is named by the year it ends (Sep 2025 = FY2026).
-- Built with a digits cross join because Fabric Warehouse does not support recursive CTEs.
with digits as (
    select n from (values (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)
),
numbers as (
    select a.n + 10 * b.n + 100 * c.n + 1000 * d.n as n
    from digits a cross join digits b cross join digits c cross join digits d
),
days as (
    select dateadd(day, n, cast('{{ var("data_start") }}' as date)) as date_day
    from numbers
    where dateadd(day, n, cast('{{ var("data_start") }}' as date)) <= cast('{{ var("report_end") }}' as date)
)

select
    cast(convert(char(8), date_day, 112) as int)              as date_key,
    date_day,
    year(date_day)                                             as calendar_year,
    month(date_day)                                            as month_number,
    cast(datename(month, date_day) as varchar(10))             as month_name,  -- Fabric has no nvarchar; datename returns it
    datefromparts(year(date_day), month(date_day), 1)          as month_start,
    eomonth(date_day)                                          as month_end,
    case when month(date_day) >= 9 then year(date_day) + 1 else year(date_day) end as fiscal_year,
    concat('FY', case when month(date_day) >= 9 then year(date_day) + 1 else year(date_day) end) as fiscal_year_label,
    (month(date_day) + 3) % 12 + 1                             as fiscal_month_number,
    -- academic year runs Oct–Sep (EUBS accreditation reports), named by its start year: Oct 2025 = 2025/26
    case when month(date_day) >= 10 then year(date_day) else year(date_day) - 1 end as academic_year_start,
    concat(case when month(date_day) >= 10 then year(date_day) else year(date_day) - 1 end, '/',
           right(cast(case when month(date_day) >= 10 then year(date_day) + 1 else year(date_day) end as varchar(4)), 2)) as academic_year_label,
    case when date_day <= cast('{{ var("actuals_end") }}' as date) then 1 else 0 end as is_actuals_period,
    case when date_day between cast('{{ var("report_start") }}' as date)
                           and cast('{{ var("report_end") }}' as date) then 1 else 0 end as is_reporting_window
from days
