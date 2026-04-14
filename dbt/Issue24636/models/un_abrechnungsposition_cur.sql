{{
  config(
    materialized='table'
  )
}}

with source_data as (
    select 'ABC001' as dp_AbrechnungspositionHK, 100 as Quantity, 10.50 as UnitPrice
    union all
    select 'ABC002' as dp_AbrechnungspositionHK, 200 as Quantity, 20.25 as UnitPrice
    union all
    select 'ABC003' as dp_AbrechnungspositionHK, 150 as Quantity, 15.75 as UnitPrice
)

select *
from source_data
