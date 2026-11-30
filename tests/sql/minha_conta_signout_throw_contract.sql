-- Read-only regression contract for sign-out exception handling.
select
  'minha_conta_signout_throw_contract_passed' as contract,
  exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid=p.pronamespace
    where n.nspname='auth' and p.proname='sign_out'
  ) is not true as contract_passed;
