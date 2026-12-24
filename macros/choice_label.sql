{# Turns a Dataverse choice code into its label using optionsetmetadata (as Fabric Link delivers it). #}
{% macro choice_label(entity, optionset, code_expr) -%}
(select max(m.localizedlabel)
   from {{ source('crm', 'optionsetmetadata') }} m
  where m.entityname = '{{ entity }}'
    and m.optionsetname = '{{ optionset }}'
    and m.[option] = try_cast({{ code_expr }} as int))
{%- endmacro %}
