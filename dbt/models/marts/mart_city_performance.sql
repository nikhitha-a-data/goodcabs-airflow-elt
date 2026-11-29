{{ config(materialized='table') }}

with trips as (
    select * from {{ ref('stg_trips') }}
),
cities as (
    select * from {{ ref('stg_cities') }}
),
dates as (
    select * from {{ ref('stg_dates') }}
)

select
    c.city_id,
    c.city_name,
    d.start_of_month,
    d.month_name,
    count(t.trip_id) as total_trips,
    sum(t.distance_travelled_km) as total_distance_km,
    avg(t.distance_travelled_km) as avg_distance_km
from trips t
left join cities c
    on t.city_id = c.city_id
left join dates d
    on cast(t.date as date) = cast(d.date as date)
group by
    c.city_id,
    c.city_name,
    d.start_of_month,
    d.month_name