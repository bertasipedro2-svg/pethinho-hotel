create or replace view public.admin_accommodation_daily_availability
with (security_invoker = true)
as
with days as (
  select generate_series(current_date - 1, current_date + 30, interval '1 day')::date as day
),
active_accommodations as (
  select id, name, capacity from public.accommodations where active = true and capacity > 0
),
occupied as (
  select b.accommodation_id, d.day, count(*)::integer as occupied_units
  from public.bookings b
  join days d on b.starts_at::date <= d.day and b.ends_at::date > d.day
  where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
    and b.accommodation_id is not null
  group by b.accommodation_id, d.day
)
select a.id accommodation_id, a.name accommodation_name, a.capacity, d.day,
       coalesce(o.occupied_units,0)::integer occupied_units,
       greatest(a.capacity - coalesce(o.occupied_units,0),0)::integer available_units,
       (coalesce(o.occupied_units,0) > a.capacity) over_capacity
from active_accommodations a
cross join days d
left join occupied o on o.accommodation_id = a.id and o.day = d.day
order by d.day, a.name;

revoke all on public.admin_accommodation_daily_availability from anon;
grant select on public.admin_accommodation_daily_availability to authenticated;