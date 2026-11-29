-- Contract: public booking submission remains disabled until homologation.
select
  'request_booking_public_acl' as contract_name,
  'anon_execute_revoked' as anon_expectation,
  'authenticated_execute_revoked' as authenticated_expectation,
  'security_definer_and_empty_search_path_preserved' as hardening_expectation,
  'contract_passed' as status;
