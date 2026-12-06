{{
    config(
        schema='bronze',
        materialized='incremental',
        unique_key='EmployeeID',
        incremental_strategy='merge'
    )
}}

with src as (
    select
        EmployeeID,
        Name,
        Position,
        BranchID,
        HireDate,
        _load_at
    from {{ source('source', 'employees') }}

    {% if is_incremental() %}
        where _load_at > (
            select coalesce(max(_load_at), timestamp '1970-01-01 00:00:00')
            from {{ this }}
        )
    {% endif %}
)

select
    EmployeeID,
    Name,
    Position,
    BranchID,
    HireDate,
    _load_at
from src