{#- The client's order filters (vars), as one SQL predicate on shopify_orders columns.
    Single source for shopify_orders.is_included, which drives customer_order_index and the reporting order set. -#}
{%- macro shopify_order_filter() -%}
{%- set sales_channel_exclusion_list = "'"~var("sales_channel_exclusion").split('|')|join("','")~"'" -%}
{%- set sales_channel_inclusion_list = "'"~var("sales_channel_inclusion").split('|')|join("','")~"'" -%}
{%- set shipping_country_exclusion_list = "'"~var("shipping_countries_excluded").split('|')|join("','")~"'" -%}
{%- set shipping_country_inclusion_list = "'"~var("shipping_countries_included").split('|')|join("','")~"'" -%}
    (order_tags !~* '{{ var("order_tags_keyword_exclusion")}}' OR order_tags IS NULL)
    AND (email !~* '{{ var("email_address_exclusion")}}' OR email IS NULL)
    {%- if var('financial_status') != 'dummy' %}
    AND financial_status ~* '{{ var("financial_status")}}'
    {%- endif %}
    {%- if var('order_test') != 'dummy' %}
    AND "test" !~* '{{ var("order_test")}}'
    {%- endif %}
    {%- if var('shipping_countries_excluded') != 'dummy' %}
    AND (shipping_address_country_code NOT IN ({{ shipping_country_exclusion_list }}) OR shipping_address_country_code IS NULL)
    {%- endif %}
    {%- if var('shipping_countries_included') != 'dummy' %}
    AND shipping_address_country_code IN ({{ shipping_country_inclusion_list }})
    {%- endif %}
    {%- if var('sales_channel_exclusion') != 'dummy' %}
    AND (source_name NOT IN ({{ sales_channel_exclusion_list }}) OR source_name IS NULL)
    {%- endif %}
    {%- if var('sales_channel_inclusion') != 'dummy' %}
    AND source_name IN ({{ sales_channel_inclusion_list }})
    {%- endif %}
{%- endmacro -%}
