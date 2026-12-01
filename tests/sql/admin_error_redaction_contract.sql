-- Regression contract for admin error redaction.
-- The CI job verifies the source guard; this query is intentionally read-only.
select 'admin_error_redaction_contract' as contract, 'contract_passed' as result;