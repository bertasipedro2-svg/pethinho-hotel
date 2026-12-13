create or replace view public.admin_booking_validation_blockers
with (security_invoker = true)
as
select
  'service'::text as blocker_type,
  count(*)::integer as blocker_count,
  'active_service_duration_invalid'::text as blocker_code
from public.services
where active = true
  and (duration_minutes is null or duration_minutes <= 0)
union all
select
  'registration'::text,
  count(*)::integer,
  'registration_incomplete'::text
from public.profiles p
where nullif(btrim(coalesce(p.full_name,'')), '') is null
   or nullif(btrim(coalesce(p.phone,'')), '') is null
union all
select
  'operational_booking'::text,
  count(*)::integer,
  'operational_booking_present'::text
from public.bookings b
where b.status in ('approved','awaiting_payment','confirmed','checked_in','checked_out','completed')
union all
select
  'accommodation'::text,
  count(*)::integer,
  'active_accommodation_invalid'::text
from public.accommodations a
where a.active = true
  and coalesce(a.capacity,0) <= 0;

revoke all on public.admin_booking_validation_blockers from anon;
grant select on public.admin_booking_validation_blockers to authenticated;