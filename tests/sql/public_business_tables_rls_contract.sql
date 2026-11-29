-- PETHINHO HOTEL — public-schema RLS regression contract
-- Read-only contract: every business table exposed in public must keep RLS enabled.
with required_tables as (
  select unnest(array[
    'profiles',
    'pets',
    'services',
    'accommodations',
    'bookings',
    'staff_roles',
    'finance_entries',
    'hotel_applications'
  ]) as table_name
),
checks as (
  select
    count(*) filter (where c.table_schema='public' and c.table_name=r.table_name) = count(*) as required_schema_present,
    count(*) filter (where c.table_schema='public' and c.table_name=r.table_name and c.row_security='YES') = count(*) as rls_enabled
  from required_tables r
  left join information_schema.tables c
    on c.table_schema='public' and c.table_name=r.table_name
)
select
  required_schema_present,
  rls_enabled,
  (required_schema_present and rls_enabled) as public_business_tables_rls_contract_passed
from checks;
