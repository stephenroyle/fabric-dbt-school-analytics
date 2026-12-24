{# Fabric Link soft deletes: keep rows where isdelete is null/false. Works whether the Lakehouse loaded it as text or boolean. #}
{% macro not_deleted(col) -%}
isnull(lower(cast({{ col }} as varchar(10))), 'false') not in ('true', '1')
{%- endmacro %}
