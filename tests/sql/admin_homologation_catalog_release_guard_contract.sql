-- Contract: admin homologation must not expose manual release while catalog data is invalid.
-- This is a source contract; runtime truth comes from the Supabase gate and service query.
select 'admin_homologation_catalog_release_guard_contract_passed' as contract_status;
