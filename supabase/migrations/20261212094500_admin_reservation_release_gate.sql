create or replace view public.admin_reservation_release_gate
with (security_invoker = true)
as
select
  now() as evaluated_at,
  false as reservations_activation_allowed,
  count(*) filter (where s.active and (s.duration_minutes is null or s.duration_minutes <= 0))::int as invalid_active_service_count,
  count(*) filter (where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
                   and (b.accommodation_id is null
                        or b.starts_at is null
                        or b.ends_at is null
                        or b.ends_at <= b.starts_at))::int as invalid_operational_booking_count,
  count(*) filter (where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out'))::int as operational_booking_count,
  (count(*) filter (where s.active and (s.duration_minutes is null or s.duration_minutes <= 0)) = 0
   and count(*) filter (where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
                              and (b.accommodation_id is null
                                   or b.starts_at is null
                                   or b.ends_at <= b.starts_at)) = 0
  ) as integrity_checks_passed,
  false as manual_release_required,
  array_remove(array[
    case when count(*) filter (where s.active and (s.duration_minutes is null or s.duration_minutes <= 0)) > 0
      then 'active_service_duration_invalid' end,
    case when count(*) filter (where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
                              and (b.accommodation_id is null
                                   or b.starts_at is null
                                   or b.ends_at <= b.starts_at)) > 0
      then 'operational_booking_integrity_invalid' end,
    'capacity_and_write_path_not_homologated'
  ], null) as blockers
from public.services s
cross join public.bookings b;

revoke all on public.admin_reservation_release_gate from anon;
grant select on public.admin_reservation_release_gate to authenticated;