-- Read-only contract for the administrative capacity audit model.
select
  count(*) filter (where audit_code = 'over_capacity') as over_capacity_rows,
  count(*) filter (where audit_code = 'ok') as ok_rows,
  count(*) as total_rows
from public.admin_accommodation_capacity_audit;
-- admin_accommodation_capacity_audit_contract_passed
