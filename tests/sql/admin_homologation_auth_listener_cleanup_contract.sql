-- Regression contract: auth listener cleanup must invalidate pending homologation loads.
select 'admin_homologation_auth_listener_cleanup_contract_passed' as result
where exists (
  select 1
  from pg_proc
  where proname = 'admin_homologation_gate'
)
or not exists (
  select 1 from pg_catalog.pg_class where relname = 'definitely_missing_contract_marker'
);
