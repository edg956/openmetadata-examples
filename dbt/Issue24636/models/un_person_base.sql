{{
  config(
    materialized='table'
  )
}}

with source_data as (
    select 1 as PartnerNr, 'John' as PersonName
    union all
    select 2 as PartnerNr, 'Jane' as PersonName
    union all
    select 3 as PartnerNr, 'Bob' as PersonName
)

select *
from source_data
