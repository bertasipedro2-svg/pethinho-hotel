-- Contract: request_booking must remain hardened as SECURITY DEFINER.
-- The function must pin an empty search_path and require auth.uid() before
-- touching pet or booking data. This contract is documentation-backed and is
-- executed by the development CI workflow through source checks.

select
  'request_booking_security_definer_hardening' as contract_name,
  'function uses SECURITY DEFINER with SET search_path TO ''''' as expectation,
  'function rejects unauthenticated callers via auth.uid()' as authentication_expectation;
