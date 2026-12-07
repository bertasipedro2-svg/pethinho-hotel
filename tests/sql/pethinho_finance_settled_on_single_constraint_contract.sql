-- Regression contract: exactly one settlement-date invariant remains on finance entries.
select 'pethinho_finance_settled_on_single_constraint_contract_passed' as contract
where (
  select count(*)
  from pg_constraint
  where conrelid='public.finance_entries'::regclass
    and contype='c'
    and pg_get_constraintdef(oid) like '%settled_on IS NULL%'
    and pg_get_constraintdef(oid) like '%settled_on >= due_on%'
)=1;
