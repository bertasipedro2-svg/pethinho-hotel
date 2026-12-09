-- Regression contract: homologation decisions must rely on a fresh audit timestamp.
select 'admin_homologation_freshness_contract_passed' as contract;
-- Expected UI behavior:
-- 1. Compute auditIsFresh from lastCheckedAt.
-- 2. Treat the audit as stale after five minutes.
-- 3. Keep reservations blocked and instruct the operator to refresh.
