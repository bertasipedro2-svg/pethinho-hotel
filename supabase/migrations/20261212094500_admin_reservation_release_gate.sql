create or replace view public.admin_reservation_release_gate
with (security_invoker = true)
as
select
  now() as evaluated_at,
  false as reservations_activation_allowed,
  (select count(*)::int from public.services s
   where s.active and (s.duration_minutes is null or s.duration_minutes <= 0)) as invalid_active_service_count,
  (select count(*)::int from public.bookings b
   where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
     and (b.accommodation_id is null or b.starts_at is null or b.ends_at is null or b.ends_at <= b.starts_at)) as invalid_operational_booking_count,
  (select count(*)::int from public.bookings b
   where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')) as operational_booking_count,
  ((select count(*) from public.services s where s.active and (s.duration_minutes is null or s.duration_minutes <= 0)) = 0
   and
   (select count(*) from public.bookings b
    where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
      and (b.accommodation_id is null or b.starts_at is null or b.ends_at is null or b.ends_at <= b.starts_at)) = 0
  ) as integrity_checks_passed,
  false as manual_release_required,
  array_remove(array[
    case when (select count(*) from public.services s where s.active and (s.duration_minutes is null or s.duration_minutes <= 0)) > 0
      then 'active_service_duration_invalid' end,
    case when (select count(*) from public.bookings b
               where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
                 and (b.accommodation_id is null or b.starts_at is null or b.ends_at is null or b.ends_at <= b.starts_at)) > 0
      then 'operational_booking_integrity_invalid' end,
    'capacity_and_write_path_not_homologated'
  ], null) as blockers;

revoke all on public.admin_reservation_release_gate from anon;
grant select on public.admin_reservation_release_gate to authenticated;