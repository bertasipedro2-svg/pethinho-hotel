-- Regression contract for actionable homologation audit.
select 'admin_homologation_actionable_audit_contract_passed' as contract
where exists (
  select 1 from pg_views
  where schemaname='public' and viewname='admin_homologation_gate'
)
and exists (
  select 1 from pg_views
  where schemaname='public' and viewname='admin_booking_integrity_issues'
);
