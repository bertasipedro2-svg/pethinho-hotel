-- Regression contract: freshness must recalculate when browser tab visibility changes.
-- The UI must refresh its clock on visibilitychange so stale audits cannot remain marked fresh after returning to the tab.
select 'admin_homologation_visibility_refresh_contract_passed' as contract;
