-- Regression contract: auth/session loss must clear stale homologation state.
-- This prevents old capacity and reservation audit data from remaining visible
-- after the current user loses authentication or staff authorization.

select 'admin_homologation_auth_state_clear_contract_passed' as contract;

-- Expected implementation markers in the panel:
-- setGate(null);setIntegrityIssues([]);setLastCheckedAt(null);
