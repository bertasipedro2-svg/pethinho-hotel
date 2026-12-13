create or replace view public.admin_accommodation_daily_availability_90_days
with (security_invoker = true)
as
with calendar_days as (
  select generate_series(current_date,current_date + interval '89 days',interval '1 day')::date as calendar_date
),
active_accommodations as (
  select id, name, capacity from public.accommodations where active = true and capacity > 0
),
daily as (
  select a.id as accommodation_id,a.name as accommodation_name,a.capacity,d.calendar_date,
    count(distinct b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < (d.calendar_date + interval '1 day')
        and b.ends_at > d.calendar_date
        and b.accommodation_id = a.id
    )::integer as occupied_bookings
  from active_accommodations a cross join calendar_days d
  left join public.bookings b on b.accommodation_id = a.id
  group by a.id,a.name,a.capacity,d.calendar_date
)
select accommodation_id,accommodation_name,calendar_date,capacity,occupied_bookings,
  greatest(capacity - occupied_bookings,0)::integer as available_capacity,
  (occupied_bookings < capacity) as can_accept_controlled_booking,
  case when occupied_bookings >= capacity then 'at_capacity' else 'available' end as availability_status
from daily
order by calendar_date, accommodation_name;

revoke all on table public.admin_accommodation_daily_availability_90_days from anon, public;
grant select on table public.admin_accommodation_daily_availability_90_days to authenticated;
