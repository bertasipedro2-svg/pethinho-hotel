-- Read-only diagnostic model for staff/admin homologation.
create or replace view public.admin_booking_integrity_issues
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  b.service_id,
  s.name as service_name,
  s.active as service_active,
  b.accommodation_id,
  a.name as accommodation_name,
  a.active as accommodation_active,
  case
    when b.ends_at <= b.starts_at then 'invalid_interval'
    when s.id is null then 'missing_service'
    when not s.active then 'inactive_service'
    when b.accommodation_id is not null and a.id is null then 'missing_accommodation'
    when b.accommodation_id is not null and not a.active then 'inactive_accommodation'
    else 'unknown'
  end as issue_code
from public.bookings b
left join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id
where b.status in ('approved','awaiting_payment','confirmed','checked_in','checked_out','completed')
  and (
    b.ends_at <= b.starts_at
    or s.id is null
    or not s.active
    or (b.accommodation_id is not null and (a.id is null or not a.active))
  );
