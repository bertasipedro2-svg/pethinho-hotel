create or replace function public.admin_get_homologation_release_status()
returns table (
  release_blocked boolean,
  invalid_active_services bigint,
  incomplete_profiles bigint,
  transition_candidates bigint,
  operational_bookings bigint,
  finance_entries bigint,
  next_safe_action text
)
language sql
security invoker
set search_path = public
as $$
  with service_state as (
    select count(*) filter (where active and coalesce(duration_minutes, 0) <= 0) as invalid_active_services
    from public.services
  ),
  profile_state as (
    select count(*) filter (
      where nullif(btrim(coalesce(full_name, '')), '') is null
         or nullif(btrim(coalesce(phone, '')), '') is null
    ) as incomplete_profiles
    from public.profiles
  ),
  booking_state as (
    select
      count(*) filter (where status in ('pending','approved','awaiting_payment','confirmed')) as transition_candidates,
      count(*) filter (where status in ('approved','awaiting_payment','confirmed','checked_in','checked_out')) as operational_bookings
    from public.bookings
  ),
  finance_state as (
    select count(*) as finance_entries from public.finance_entries
  )
  select
    (s.invalid_active_services > 0
      or p.incomplete_profiles > 0
      or b.transition_candidates = 0
      or b.operational_bookings > 0
      or f.finance_entries > 0) as release_blocked,
    s.invalid_active_services,
    p.incomplete_profiles,
    b.transition_candidates,
    b.operational_bookings,
    f.finance_entries,
    case
      when s.invalid_active_services > 0 then 'FIX_INVALID_ACTIVE_SERVICE'
      when p.incomplete_profiles > 0 then 'COMPLETE_PROFILE_REGISTRATIONS'
      when b.transition_candidates = 0 then 'CREATE_CONTROLLED_HOMOLOGATION_BOOKING'
      when b.operational_bookings > 0 then 'VALIDATE_OPERATIONAL_BOOKING_TRANSITIONS'
      when f.finance_entries > 0 then 'REVIEW_FINANCE_LEDGER'
      else 'READY_FOR_MANUAL_HOMOLOGATION_REVIEW'
    end
  from service_state s
  cross join profile_state p
  cross join booking_state b
  cross join finance_state f;
$$;

revoke all on function public.admin_get_homologation_release_status() from public, anon;
grant execute on function public.admin_get_homologation_release_status() to authenticated;
