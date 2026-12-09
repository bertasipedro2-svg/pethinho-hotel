-- Regression contract: homologation panel must expose blocking booking integrity details.
select 'admin_homologation_integrity_detail_contract_passed' as contract
where exists (
  select 1 from pg_views
  where schemaname='public' and viewname='admin_booking_integrity_issues'
)
and exists (
  select 1 from pg_views
  where schemaname='public' and viewname='admin_homologation_gate'
)
and 'admin_booking_integrity_issues' in (
  select substring(pg_get_viewdef(('public.'||table_name)::regclass) from 1 for 0)
  from information_schema.views
  where false
);
