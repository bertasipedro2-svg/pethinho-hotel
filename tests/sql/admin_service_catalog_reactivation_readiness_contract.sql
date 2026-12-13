-- Read-only contract for service reactivation readiness.
select
  count(*) = (select count(*) from public.services) as row_count_matches_services,
  bool_and(reactivation_ready = (active = true and coalesce(duration_minutes, 0) > 0)) as readiness_formula_consistent,
  count(*) filter (where readiness_reason = 'active_duration_missing_or_invalid') as invalid_active_rows
from public.admin_service_catalog_reactivation_readiness;

select has_table_privilege('anon', 'public.admin_service_catalog_reactivation_readiness', 'SELECT') = false as anon_select_revoked,
       has_table_privilege('authenticated', 'public.admin_service_catalog_reactivation_readiness', 'SELECT') = true as authenticated_select_granted;
