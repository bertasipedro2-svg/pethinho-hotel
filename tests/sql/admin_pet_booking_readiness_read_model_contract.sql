-- Contract for public.admin_pet_booking_readiness
select
  (select count(*) from public.admin_pet_booking_readiness) = (select count(*) from public.pets) as row_count_matches_pets,
  not exists (
    select 1 from public.admin_pet_booking_readiness
    where booking_blocked is false and primary_blocker <> 'ready_for_controlled_booking'
  ) as readiness_formula_consistent,
  has_table_privilege('anon', 'public.admin_pet_booking_readiness', 'SELECT') = false as anon_select_revoked,
  has_table_privilege('authenticated', 'public.admin_pet_booking_readiness', 'SELECT') = true as authenticated_select_granted;
