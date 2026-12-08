create or replace view public.admin_booking_calendar_daily_occupancy
with (security_invoker = true) as
select
  b.accommodation_id,
  a.name as accommodation_name,
  (series.day at time zone 'America/Sao_Paulo')::date as stay_date,
  count(*)::int as occupied_bookings,
  a.capacity,
  greatest(a.capacity - count(*)::int, 0) as available_capacity
from public.bookings b
join public.accommodations a on a.id = b.accommodation_id
cross join lateral generate_series(
  date_trunc('day', b.starts_at at time zone 'America/Sao_Paulo'),
  date_trunc('day', (b.ends_at - interval '1 second') at time zone 'America/Sao_Paulo'),
  interval '1 day'
) as series(day)
where b.accommodation_id is not null
  and a.active = true
  and b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
  and b.ends_at > b.starts_at
group by b.accommodation_id, a.name, a.capacity, series.day
order by stay_date, accommodation_name;