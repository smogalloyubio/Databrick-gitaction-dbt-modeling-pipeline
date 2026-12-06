
{{
    config(
        schema='silver',
        materialized='table',
        tblproperties={
            'delta.feature.allowColumnDefaults': 'supported'
        }
    )
}}

with emp as (
    select
        cast(EmployeeID as int) as employee_id,
        trim(Name) as full_name,
        split_part(trim(Name), ' ', 1) as first_name,
        split_part(trim(Name), ' ', 2) as last_name,
        trim(Position) as position,
        cast(BranchID as int) as branch_id,
        cast(HireDate as date) as hire_date,
        cast(months_between(current_date(), cast(HireDate as date)) / 12 as decimal(5, 1)) as tenure_years,
        _load_at as employee_load_at
    from {{ ref('bronze_dim_employees') }}
    where EmployeeID is not null
),

br as (
    select
        cast(BranchID as int) as branch_id,
        trim(BranchName) as branch_name,
        trim(BranchAddress) as branch_address,
        regexp_replace(trim(BranchPhoneNumber), '[^0-9]', '') as branch_phone_digits,
        trim(BranchPhoneNumber) as branch_phone_formatted
    from {{ ref('bronze_dim_branch') }}
    where BranchID is not null
)

select
    emp.employee_id,
    emp.full_name,
    emp.first_name,
    emp.last_name,
    emp.position,
    emp.hire_date,
    emp.tenure_years,
    emp.branch_id,
    coalesce(br.branch_name, 'Unassigned') as branch_name,
    br.branch_address,
    br.branch_phone_formatted,
    br.branch_phone_digits,
    emp.employee_load_at
from emp
left join br
    on emp.branch_id = br.branch_id



