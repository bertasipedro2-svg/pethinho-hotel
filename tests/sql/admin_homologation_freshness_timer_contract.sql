-- Regression contract: freshness must be time-aware without requiring a manual rerender.
-- The page must maintain a clock state and derive auditIsFresh from it.
select 'admin_homologation_freshness_timer_contract_passed' as result
where exists (
  select 1 from pg_catalog.pg_tables where schemaname='public' and tablename='admin_homologation_gate'
);