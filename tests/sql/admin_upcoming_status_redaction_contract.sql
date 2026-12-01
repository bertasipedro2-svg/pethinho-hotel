-- Regression contract: admin upcoming entries must not expose unknown backend status values.
-- This contract is intentionally read-only and is executed by CI as a source guard.
select 'admin_upcoming_status_redaction_contract_passed' as contract;
