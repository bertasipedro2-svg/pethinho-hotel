create or replace view public.admin_booking_availability_conflicts
with (security_invoker = true)
as
select
  b1.id as booking_id,
  b2.id as conflicting_booking_id,
  b1.accommodation_id,
  b1.starts_at as booking_starts_at,
  b1.ends_at as booking_ends_at,
  b2.starts_at as conflicting_starts_at,
  b2.ends_at as conflicting_ends_at,
  b1.status as booking_status,
  b2.status as conflicting_status
from public.bookings b1
join public.bookings b2
  on b1.accommodation_id is not null
 and b1.accommodation_id = b2.accommodation_id
 and b1.id < b2.id
 and tstzrange(b1.starts_at, b1.ends_at, '[)') && tstzrange(b2.starts_at, b2.ends_at, '[)')
where b1.status not in ('cancelled','no_show','completed')
  and b2.status not in ('cancelled','no_show','completed');

revoke all on public.admin_booking_availability_conflicts from anon;
grant select on public.admin_booking_availability_conflicts to authenticated;
