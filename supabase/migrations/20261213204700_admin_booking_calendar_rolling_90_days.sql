create or replace view public.admin_booking_calendar_rolling_90_days
with (security_invoker = true)
as
with calendar_days as (
  select generate_series(
    current_date,
    current_date + interval '89 days',
    interval '1 day'
  )::date as calendar_date
),
active_capacity as (
  select coalesce(sum(capacity), 0)::integer as total_capacity
  from public.accommodations
  where active = true
),
daily_bookings as (
  select
    cd.calendar_date,
    count(distinct b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < (cd.calendar_date + interval '1 day')
        and b.ends_at > cd.calendar_date
    )::integer as operational_bookings,
    count(distinct b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < (cd.calendar_date + interval '1 day')
        and b.ends_at > cd.calendar_date
        and b.accommodation_id is not null
    )::integer as accommodation_bookings
  from calendar_days cd
  left join public.bookings b on true
  group by cd.calendar_date
)
select
  d.calendar_date,
  c.total_capacity,
  d.operational_bookings,
  d.accommodation_bookings,
  greatest(c.total_capacity - d.accommodation_bookings, 0)::integer as available_capacity,
  (c.total_capacity > 0 and d.accommodation_bookings < c.total_capacity) as can_accept_controlled_booking,
  case
    when c.total_capacity = 0 then 'no_active_capacity'
    when d.accommodation_bookings >= c.total_capacity then 'at_capacity'
    else 'available'
  end as availability_status
from daily_bookings d
cross join active_capacity c
order by d.calendar_date;

revoke all on table public.admin_booking_calendar_rolling_90_days from anon, public;
grant select on table public.admin_booking_calendar_rolling_90_days to authenticated;
