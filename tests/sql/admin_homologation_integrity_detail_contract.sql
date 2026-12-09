-- Regression contract for the admin homologation integrity detail.
select 'admin_homologation_integrity_detail_contract_passed' as contract
where exists (
  select 1
  from pg_views
  where schemaname = 'public'
    and viewname = 'admin_booking_integrity_issues'
)
and exists (
  select 1
  from pg_views
  where schemaname = 'public'
    and viewname = 'admin_homologation_gate'
);
