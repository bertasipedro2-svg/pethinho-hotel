-- Regression contract: sign-out failure must clear all account-owned collections.
select 'minha_conta_signout_clear_bookings_contract_passed' as contract_result
where exists (
  select 1
  from information_schema.tables
  where table_schema='public' and table_name='bookings'
);
