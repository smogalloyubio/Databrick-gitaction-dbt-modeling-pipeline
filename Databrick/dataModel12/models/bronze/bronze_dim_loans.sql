{{config(
    schema='bronze',
    materialized='incremental',
    unique_key='LoanID',
    incremental_strategy='merge'
)}}
select 
    *,
    _load_at
from {{ source('source', 'loans') }}

{% if is_incremental() %}
where _load_at > (
    select coalesce(max(_load_at), timestamp '1970-01-01 00:00:00')
    from {{ this }}
)
{% endif %}