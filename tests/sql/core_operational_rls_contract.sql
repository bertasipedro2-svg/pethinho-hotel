-- Contract: core operational tables must keep RLS enabled.
-- This is a verification contract; it intentionally performs no data mutation.
select
  case
    when count(*) = 8
    then 'pethinho_core_rls_contract_passed'
    else 'pethinho_core_rls_contract_failed'
  end as contract_status
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in (
    'profiles',
    'pets',
    'services',
    'accommodations',
    'bookings',
    'staff_roles',
    'finance_entries',
    'hotel_applications'
  )
  and c.relrowsecurity = true;
