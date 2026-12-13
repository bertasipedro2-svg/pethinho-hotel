-- Contract for admin_controlled_booking_fixture_readiness
select
  count(*) = 1 as returns_one_row,
  bool_and(controlled_booking_fixture_ready = false) as blocked_until_valid_fixture
from public.admin_controlled_booking_fixture_readiness;

select has_table_privilege('anon', 'public.admin_controlled_booking_fixture_readiness', 'select') = false as anon_select_revoked;
select has_table_privilege('authenticated', 'public.admin_controlled_booking_fixture_readiness', 'select') = true as authenticated_select_granted;