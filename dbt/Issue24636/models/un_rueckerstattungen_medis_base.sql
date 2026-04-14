{{
  config(
    materialized='table'
  )
}}

with source_data as (
    select 1 as PersonNr, 100.00 as Amount, 'EUR' as Currency
    union all
    select 2 as PersonNr, 200.50 as Amount, 'EUR' as Currency
    union all
    select 3 as PersonNr, 150.75 as Amount, 'EUR' as Currency
)

select *
from source_data
