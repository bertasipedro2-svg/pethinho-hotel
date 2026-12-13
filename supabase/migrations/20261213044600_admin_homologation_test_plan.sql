create or replace view public.admin_homologation_test_plan
with (security_invoker = true)
as
with state as (
  select
    (select count(*) from public.profiles) as profiles_count,
    (select count(*) from public.pets) as pets_count,
    (select count(*) from public.services where active and coalesce(duration_minutes,0) > 0) as active_valid_services,
    (select count(*) from public.services where active and coalesce(duration_minutes,0) <= 0) as active_invalid_services,
    (select count(*) from public.accommodations where active and capacity > 0) as active_accommodations,
    (select count(*) from public.bookings where status in ('confirmed','awaiting_payment')) as transition_candidates,
    (select count(*) from public.bookings where status = 'completed') as completed_bookings,
    (select count(*) from public.finance_entries) as finance_entries
)
select
  now() as evaluated_at,
  s.profiles_count,
  s.pets_count,
  s.active_valid_services,
  s.active_invalid_services,
  s.active_accommodations,
  s.transition_candidates,
  s.completed_bookings,
  s.finance_entries,
  (s.profiles_count > 0 and s.pets_count > 0 and s.active_valid_services > 0 and s.active_accommodations > 0) as prerequisites_for_draft_booking,
  (s.transition_candidates > 0) as prerequisites_for_transition_test,
  case
    when s.active_invalid_services > 0 then 'FIX_INVALID_ACTIVE_SERVICE'
    when s.profiles_count = 0 or s.pets_count = 0 then 'COMPLETE_REGISTRATION'
    when s.active_valid_services = 0 or s.active_accommodations = 0 then 'COMPLETE_CATALOG'
    when s.transition_candidates = 0 then 'CREATE_CONTROLLED_HOMOLOGATION_BOOKING'
    else 'RUN_CHECKIN_CHECKOUT_TESTS'
  end as next_safe_action,
  case
    when s.active_invalid_services > 0 or s.profiles_count = 0 or s.pets_count = 0
      or s.active_valid_services = 0 or s.active_accommodations = 0 or s.transition_candidates = 0
    then false else true
  end as homologation_path_ready
from state s;

revoke all on public.admin_homologation_test_plan from public, anon;
grant select on public.admin_homologation_test_plan to authenticated;
