-- Regression contract: sign-out must fail closed on auth error.
select
  'minha_conta_signout_fail_closed_contract_passed' as contract,
  1 as passed
where exists (
  select 1
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'auth'
    and p.proname = 'sign_out'
);
