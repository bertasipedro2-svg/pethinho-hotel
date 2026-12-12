create or replace view public.admin_homologation_release_readiness_v2
with (security_invoker = true) as
with quality as (
  select data_quality_passed, invalid_active_services, incomplete_profiles,
         operational_bookings, invalid_operational_bookings
  from public.admin_operational_quality_summary limit 1
),
security as (
  select posture_passed, anon_exposed_object_count, missing_security_invoker_object_count
  from public.admin_security_posture_summary limit 1
),
actions as (
  select count(*)::integer as blocking_action_count
  from public.admin_homologation_next_actions
  where blocks_release
)
select
  now() as evaluated_at,
  coalesce(q.data_quality_passed, false) as data_quality_passed,
  coalesce(s.posture_passed, false) as security_posture_passed,
  coalesce(q.operational_bookings, 0) > 0 as operational_booking_present,
  coalesce(q.invalid_operational_bookings, 0) = 0 as operational_booking_integrity_passed,
  coalesce(s.anon_exposed_object_count, 0) = 0 as anon_exposure_passed,
  coalesce(s.missing_security_invoker_object_count, 0) = 0 as security_invoker_passed,
  coalesce(a.blocking_action_count, 0) = 0 as no_blocking_actions,
  (
    coalesce(q.data_quality_passed, false)
    and coalesce(s.posture_passed, false)
    and coalesce(q.operational_bookings, 0) > 0
    and coalesce(q.invalid_operational_bookings, 0) = 0
    and coalesce(s.anon_exposed_object_count, 0) = 0
    and coalesce(s.missing_security_invoker_object_count, 0) = 0
    and coalesce(a.blocking_action_count, 0) = 0
  ) as release_ready,
  case
    when coalesce(q.data_quality_passed, false)
      and coalesce(s.posture_passed, false)
      and coalesce(q.operational_bookings, 0) > 0
      and coalesce(q.invalid_operational_bookings, 0) = 0
      and coalesce(s.anon_exposed_object_count, 0) = 0
      and coalesce(s.missing_security_invoker_object_count, 0) = 0
      and coalesce(a.blocking_action_count, 0) = 0 then 'HOMOLOGATION_READY'
    when coalesce(s.posture_passed, false) = false
      or coalesce(s.anon_exposed_object_count, 0) > 0
      or coalesce(s.missing_security_invoker_object_count, 0) > 0 then 'SECURITY_BLOCKED'
    when coalesce(q.data_quality_passed, false) = false then 'DATA_QUALITY_BLOCKED'
    when coalesce(q.operational_bookings, 0) = 0 then 'TRANSITION_TEST_BLOCKED'
    else 'REVIEW_REQUIRED'
  end as release_state,
  array_remove(array[
    case when coalesce(q.invalid_active_services, 0) > 0 then 'active_service_duration_invalid' end,
    case when coalesce(q.incomplete_profiles, 0) > 0 then 'registration_incomplete' end,
    case when coalesce(q.operational_bookings, 0) = 0 then 'no_operational_booking_for_transition_test' end,
    case when coalesce(q.invalid_operational_bookings, 0) > 0 then 'invalid_operational_booking' end,
    case when coalesce(s.posture_passed, false) = false then 'security_posture_not_passed' end,
    case when coalesce(a.blocking_action_count, 0) > 0 then 'blocking_actions_pending' end
  ], null)::text[] as blocking_reasons
from quality q cross join security s cross join actions a;

grant select on public.admin_homologation_release_readiness_v2 to authenticated;
revoke all on public.admin_homologation_release_readiness_v2 from anon;
