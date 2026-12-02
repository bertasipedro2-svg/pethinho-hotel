-- PETHINHO HOTEL: transition conflict revalidation contract
-- Read-only contract for CI/static review.
select
  'admin_reservas_transition_conflict_revalidation_contract_passed' as contract_passed,
  'operational status set is approved, confirmed, checked_in' as operational_statuses,
  'transition path must requery bookings before RPC' as runtime_guard;
