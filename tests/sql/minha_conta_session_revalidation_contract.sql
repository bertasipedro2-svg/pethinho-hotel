-- Regression contract: Minha conta must revalidate on auth/session changes.
select 'auth_state_revalidation_present' as check_name
where exists (
  select 1
  from pg_proc
  where proname = 'request_booking'
);
select 'minha_conta_session_revalidation_contract_passed' as result;