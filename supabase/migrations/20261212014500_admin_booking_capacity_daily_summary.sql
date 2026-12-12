-- PETHINHO HOTEL: administrative daily capacity summary for homologation.
create or replace view public.admin_booking_capacity_daily_summary
with (security_invoker = true)
as
with days as (
  select gs::date as day
  from generate_series(current_date - 1, current_date + 30, interval '1 day') gs
),
capacity as (
  select coalesce(sum(capacity),0)::integer as total_capacity
  from public.accommodations
  where active = true
),
occupancy as (
  select d.day,
         count(distinct b.id)::integer as occupied_units,
         count(distinct b.pet_id)::integer as occupied_pets
  from days d
  left join public.bookings b
    on b.starts_at < (d.day + interval '1 day')
   and b.ends_at > d.day::timestamp
   and b.status not in ('cancelled','no_show','completed')
  group by d.day
)
select o.day,
       c.total_capacity,
       o.occupied_units,
       o.occupied_pets,
       greatest(c.total_capacity - o.occupied_units, 0)::integer as available_units,
       (o.occupied_units > c.total_capacity) as over_capacity
from occupancy o
cross join capacity c
order by o.day;
