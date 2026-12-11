create or replace view public.admin_booking_calendar_daily_capacity as
with days as (
  select generate_series(
    current_date,
    current_date + interval '90 days',
    interval '1 day'
  )::date as day
),
capacity as (
  select coalesce(sum(capacity),0)::int as total_capacity
  from public.accommodations
  where active = true
),
occupancy as (
  select d.day,
         count(b.id)::int as occupied_units
  from days d
  left join public.bookings b
    on b.starts_at::date <= d.day
   and b.ends_at::date > d.day
   and b.status not in ('cancelled','rejected')
  group by d.day
)
select o.day,
       c.total_capacity,
       o.occupied_units,
       greatest(c.total_capacity - o.occupied_units, 0)::int as available_units,
       (o.occupied_units > c.total_capacity and c.total_capacity > 0) as over_capacity
from occupancy o
cross join capacity c
order by o.day;