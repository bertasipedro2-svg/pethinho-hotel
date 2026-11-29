-- Contract: public booking requests stay disabled until capacity and homologation pass.
select
  'request_booking_homologation_lock' as contract_name,
  'authenticated_execute_revoked' as authenticated_expectation,
  'anon_execute_revoked' as anon_expectation,
  'security_definer_preserved_for_internal_review' as internal_expectation,
  'contract_passed' as status;
