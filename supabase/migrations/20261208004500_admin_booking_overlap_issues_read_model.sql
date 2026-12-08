create or replace view public.admin_booking_overlap_issues
with (security_invoker = true) as
select
  a.id as accommodation_id,
  a.name as accommodation_name,
  b1.id as booking_id,
  b2.id as conflicting_booking_id,
  b1.starts_at as booking_starts_at,
  b1.ends_at as booking_ends_at,
  b2.starts_at as conflicting_starts_at,
  b2.ends_at as conflicting_ends_at,
  b1.status as booking_status,
  b2.status as conflicting_status
from public.bookings b1
join public.bookings b2
  on b1.id < b2.id
 and b1.accommodation_id = b2.accommodation_id
 and b1.starts_at < b2.ends_at
 and b1.ends_at > b2.starts_at
join public.accommodations a on a.id = b1.accommodation_id
where b1.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
  and b2.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
  and a.active = true;
