-- admin_operational_kpis_contract_passed
select
  count(*) = 1 as contract_passed
from information_schema.views
where table_schema='public'
  and table_name='admin_operational_kpis';
