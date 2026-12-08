-- Read-only contract for the operational readiness audit.
select 'admin_operational_readiness_issues_contract_passed' as contract
where exists (
  select 1 from information_schema.views
  where table_schema='public' and table_name='admin_operational_readiness_issues'
)
and exists (
  select 1 from information_schema.columns
  where table_schema='public'
    and table_name='admin_operational_readiness_issues'
    and column_name='issue_code'
)
and exists (
  select 1 from information_schema.columns
  where table_schema='public'
    and table_name='admin_operational_readiness_issues'
    and column_name='issue_count'
);