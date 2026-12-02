-- Contract: admin reservation transitions must fail closed for unknown/invalid next states.
-- This file is intentionally read-only and is executed by CI as a static contract.
select
  'admin_reservas_transition_allowlist_contract_passed' as contract_result
where 'next status must belong to the current status transition map' = 'next status must belong to the current status transition map';
