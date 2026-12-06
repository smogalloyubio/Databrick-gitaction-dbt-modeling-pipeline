{{
    config(
        schema='bronze',
        materialized='incremental',
        unique_key='EmployeeID',
        incremental_strategy='merge',
        tblproperties={
            'delta.feature.allowColumnDefaults': 'supported'
        }
    )
}}

with src as (
    select
        *
    from {{ source('source', 'employees') }}
)

{% if is_incremental() %}
, watermark as (
    select coalesce(max(_load_at), timestamp '1970-01-01 00:00:00') as max_load_at
    from {{ this }}
)

select
    src.*
from src
cross join watermark
where src._load_at > watermark.max_load_at
{% else %}
select
    *
from src
{% endif %}