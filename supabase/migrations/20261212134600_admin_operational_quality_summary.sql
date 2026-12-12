create or replace view public.admin_operational_quality_summary
with (security_invoker = true)
as
with service_quality as (
  select
    count(*) filter (where active and coalesce(duration_minutes,0) <= 0) as invalid_active_services,
    count(*) filter (where coalesce(duration_minutes,0) <= 0) as invalid_services
  from public.services
),
registration_quality as (
  select
    count(*) filter (where nullif(btrim(coalesce(full_name,'')),'') is null or nullif(btrim(coalesce(phone,'')),'') is null) as incomplete_profiles
  from public.profiles
),
booking_quality as (
  select
    count(*) filter (
      where status in ('pending','approved','awaiting_payment','confirmed','checked_in')
        and (
          owner_id is null or pet_id is null or service_id is null
          or starts_at is null or ends_at is null or ends_at <= starts_at
        )
    ) as invalid_operational_bookings,
    count(*) filter (where status in ('pending','approved','awaiting_payment','confirmed','checked_in')) as operational_bookings
  from public.bookings
),
capacity_quality as (
  select
    count(*) filter (where active and coalesce(capacity,0) <= 0) as invalid_active_accommodations,
    count(*) filter (where active) as active_accommodations
  from public.accommodations
)
select
  now() as evaluated_at,
  sq.invalid_active_services,
  sq.invalid_services,
  rq.incomplete_profiles,
  bq.invalid_operational_bookings,
  bq.operational_bookings,
  cq.invalid_active_accommodations,
  cq.active_accommodations,
  (
    sq.invalid_active_services = 0
    and bq.invalid_operational_bookings = 0
    and cq.invalid_active_accommodations = 0
  ) as data_quality_passed,
  array_remove(array[
    case when sq.invalid_active_services > 0 then 'active_service_duration_invalid' end,
    case when rq.incomplete_profiles > 0 then 'registration_incomplete' end,
    case when bq.invalid_operational_bookings > 0 then 'operational_booking_invalid' end,
    case when cq.invalid_active_accommodations > 0 then 'active_accommodation_capacity_invalid' end,
    case when bq.operational_bookings = 0 then 'no_operational_booking_for_transition_test' end
  ], null) as blockers
from service_quality sq
cross join registration_quality rq
cross join booking_quality bq
cross join capacity_quality cq;

revoke all on public.admin_operational_quality_summary from anon;
grant select on public.admin_operational_quality_summary to authenticated;